// ============================================================
// DeafConnect - Web MediaPipe Hand Landmark Scanner
// ============================================================
//
// Flutter owns the camera.
// MediaPipe reads Flutter's existing <video>.
//
// Performance:
//
//   Camera
//      |
//      v
//   MediaPipe detection ~30 FPS
//      |
//      v
//   latestLandmarks
//      |
//      v
//   smooth interpolation
//      |
//      v
//   Canvas rendering ~60 FPS
//
// ============================================================

import {
  HandLandmarker,
  FilesetResolver
} from "https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@1.0.1";


// ============================================================
// GLOBAL STATE
// ============================================================

let handLandmarker = null;

let video = null;

let canvas = null;

let ctx = null;

let running = false;

let initializing = false;

let animationFrameId = null;


// ============================================================
// DETECTION SETTINGS
// ============================================================

const detectionInterval = 33;

let lastDetectionTime = 0;

let lastDetectionLogTime = 0;


// ============================================================
// LANDMARK STATE
// ============================================================

let latestLandmarks = null;

let displayedLandmarks = null;

let firstDetection = true;

let noHandFrames = 0;

const MAX_NO_HAND_FRAMES = 4;


// ============================================================
// SMOOTHING
// ============================================================
//
// Higher value = faster response.
// Lower value = smoother but more delay.
//
// 0.78 is intentionally responsive.
//

const SMOOTHING_FACTOR = 0.78;


// ============================================================
// CANVAS / VIDEO POSITION
// ============================================================

let viewRect = {
  left: 0,
  top: 0,
  width: 0,
  height: 0
};


let lastCanvasRect = {
  left: -1,
  top: -1,
  width: -1,
  height: -1
};


let lastCanvasDpr = 0;

let lastAlignmentTime = 0;

const ALIGNMENT_INTERVAL = 250;


// ============================================================
// CAMERA MIRROR
// ============================================================

let videoIsMirrored = true;


// ============================================================
// LABEL / COLLECTION
// ============================================================

let lastLabel = null;

// Latest 63 normalized landmark features.
// These are used for live sign recognition.
let latestFeatures = null;

let collecting = false;
// Stores the actual landmark samples.
let collectedSamples = [];

// Number of samples to collect.
let targetSamples = 100;

// Time between collected samples.
const COLLECTION_INTERVAL = 150;

// Last time a sample was collected.
let lastCollectionTime = 0;

// Current collection label.
let collectionLabel = "HELLO";


// ============================================================
// HAND CONNECTIONS
// ============================================================

const HAND_CONNECTIONS = [

  [0, 1],
  [1, 2],
  [2, 3],
  [3, 4],

  [0, 5],
  [5, 6],
  [6, 7],
  [7, 8],

  [5, 9],
  [9, 10],
  [10, 11],
  [11, 12],

  [9, 13],
  [13, 14],
  [14, 15],
  [15, 16],

  [13, 17],
  [17, 18],
  [18, 19],
  [19, 20],

  [0, 17]

];


// ============================================================
// INITIALIZE MEDIAPIPE
// ============================================================

async function initializeMediaPipe() {

  if (handLandmarker) {
    return true;
  }


  if (initializing) {

    while (initializing) {

      await new Promise((resolve) => {
        setTimeout(resolve, 50);
      });

    }

    return !!handLandmarker;
  }


  initializing = true;


  try {

    console.log(
      "DeafConnect: Initializing MediaPipe HandLandmarker..."
    );


    const vision =
      await FilesetResolver.forVisionTasks(
        "https://cdn.jsdelivr.net/npm/@mediapipe/tasks-vision@1.0.1/wasm"
      );


    handLandmarker =
      await HandLandmarker.createFromOptions(
        vision,
        {

          baseOptions: {

            modelAssetPath:
              "https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/1/hand_landmarker.task"

          },


          runningMode: "VIDEO",


          numHands: 1,


          minHandDetectionConfidence: 0.5,


          minHandPresenceConfidence: 0.5,


          minTrackingConfidence: 0.5

        }
      );


    console.log(
      "DeafConnect: MediaPipe HandLandmarker initialized successfully."
    );


    return true;


  } catch (error) {

    console.error(
      "DeafConnect: MediaPipe initialization failed:",
      error
    );


    handLandmarker = null;


    return false;


  } finally {

    initializing = false;

  }

}


// ============================================================
// FIND FLUTTER CAMERA VIDEO
// ============================================================

function findFlutterCameraVideo() {

  const videos =
    Array.from(
      document.querySelectorAll("video")
    );


  const candidates =
    videos.filter((candidate) => {

      if (!candidate) {
        return false;
      }

      const hasStream =
        !!candidate.srcObject;

      const hasDimensions =
        candidate.videoWidth > 0 &&
        candidate.videoHeight > 0;

      const hasSource =
        !!candidate.currentSrc ||
        !!candidate.getAttribute("src");

      const isReady =
        candidate.readyState >= 1 ||
        hasStream ||
        hasSource;

      return (
        isReady &&
        (
          hasStream ||
          hasSource ||
          hasDimensions ||
          candidate.videoWidth > 0 ||
          candidate.videoHeight > 0
        )
      );

    });


  if (candidates.length === 0) {
    return null;
  }


  candidates.sort((a, b) => {

    const areaA =
      a.videoWidth *
      a.videoHeight;


    const areaB =
      b.videoWidth *
      b.videoHeight;


    return areaB - areaA;

  });


  return candidates[0];

}


// ============================================================
// WAIT FOR FLUTTER CAMERA
// ============================================================

async function waitForFlutterCameraVideo() {

  for (
    let attempt = 0;
    attempt < 200;
    attempt++
  ) {

    const found =
      findFlutterCameraVideo();


    if (found) {

      console.log(
        "DeafConnect: Flutter camera video found:",
        found.videoWidth,
        "x",
        found.videoHeight
      );


      return found;

    }


    await new Promise((resolve) => {

      setTimeout(resolve, 100);

    });

  }


  console.error(
    "DeafConnect: Flutter camera video was not found."
  );


  return null;

}


// ============================================================
// DETECT CAMERA MIRROR
// ============================================================
//
// Your console showed:
//
// transform: matrix(-1, 0, 0, 1, 0, 0)
//
// Therefore the Flutter video itself is horizontally mirrored.
//
// The overlay canvas is separate, so we mirror the landmark
// drawing exactly once.
//

function updateCameraMirror() {

  videoIsMirrored = false;


  if (!video) {
    return;
  }


  try {

    const style =
      window.getComputedStyle(video);


    const transform =
      style.transform;


    console.log(
      "DeafConnect: Video CSS transform:",
      transform
    );


    // matrix(a,b,c,d,e,f)
    //
    // matrix(-1,0,0,1,0,0)
    // means horizontal mirror.

    if (
      transform ===
      "matrix(-1, 0, 0, 1, 0, 0)"
    ) {

      videoIsMirrored = true;

    }


    // Also check camera facing mode.

    const tracks =
      video.srcObject
        ? video.srcObject.getVideoTracks()
        : [];


    if (tracks.length > 0) {

      const settings =
        tracks[0].getSettings();


      if (
        settings.facingMode ===
        "environment"
      ) {

        videoIsMirrored = false;

      }

      if (
        settings.facingMode ===
        "user"
      ) {

        videoIsMirrored = true;

      }

    }

  } catch (error) {

    console.warn(
      "DeafConnect: Could not determine camera mirror:",
      error
    );


    videoIsMirrored = true;

  }


  console.log(
    "DeafConnect: Video mirrored:",
    videoIsMirrored
  );

}


// ============================================================
// CREATE CANVAS
// ============================================================

function createOverlayCanvas() {

  if (
    canvas &&
    ctx
  ) {

    return;

  }


  canvas =
    document.createElement(
      "canvas"
    );


  canvas.id =
    "deafconnect-mediapipe-overlay";


  canvas.setAttribute(
    "aria-hidden",
    "true"
  );


  document.body.appendChild(
    canvas
  );


  canvas.style.position =
    "fixed";


  canvas.style.pointerEvents =
    "none";


  canvas.style.zIndex =
    "2147483647";


  canvas.style.display =
    "none";


  canvas.style.margin =
    "0";


  canvas.style.padding =
    "0";


  canvas.style.border =
    "0";


  canvas.style.background =
    "transparent";


  canvas.style.boxSizing =
    "border-box";


  ctx =
    canvas.getContext(
      "2d",
      {
        alpha: true
      }
    );


  if (!ctx) {

    throw new Error(
      "DeafConnect: Could not create overlay canvas."
    );

  }


  console.log(
    "DeafConnect: Landmark overlay canvas created."
  );

}


// ============================================================
// ALIGN CANVAS WITH VIDEO
// ============================================================

function alignCanvasToVideo(
  force = false
) {

  if (
    !video ||
    !canvas ||
    !ctx
  ) {

    return null;

  }


  const rect =
    video.getBoundingClientRect();


  const left =
    rect.left;


  const top =
    rect.top;


  const width =
    rect.width;


  const height =
    rect.height;


  if (
    width <= 0 ||
    height <= 0
  ) {

    canvas.style.display =
      "none";


    return null;

  }


  const dpr =
    Math.max(
      1,
      window.devicePixelRatio || 1
    );


  const changed =

    force ||

    Math.abs(
      lastCanvasRect.left - left
    ) > 0.5 ||

    Math.abs(
      lastCanvasRect.top - top
    ) > 0.5 ||

    Math.abs(
      lastCanvasRect.width - width
    ) > 0.5 ||

    Math.abs(
      lastCanvasRect.height - height
    ) > 0.5 ||

    lastCanvasDpr !== dpr;


  if (changed) {

    canvas.style.left =
      `${left}px`;


    canvas.style.top =
      `${top}px`;


    canvas.style.width =
      `${width}px`;


    canvas.style.height =
      `${height}px`;


    const pixelWidth =
      Math.max(
        1,
        Math.round(width * dpr)
      );


    const pixelHeight =
      Math.max(
        1,
        Math.round(height * dpr)
      );


    if (
      canvas.width !==
      pixelWidth
    ) {

      canvas.width =
        pixelWidth;

    }


    if (
      canvas.height !==
      pixelHeight
    ) {

      canvas.height =
        pixelHeight;

    }


    ctx.setTransform(
      dpr,
      0,
      0,
      dpr,
      0,
      0
    );


    lastCanvasRect.left =
      left;


    lastCanvasRect.top =
      top;


    lastCanvasRect.width =
      width;


    lastCanvasRect.height =
      height;


    lastCanvasDpr =
      dpr;

  }


  canvas.style.display =
    running
      ? "block"
      : "none";


  viewRect.left =
    left;


  viewRect.top =
    top;


  viewRect.width =
    width;


  viewRect.height =
    height;


  return {

    width,
    height

  };

}


// ============================================================
// DART VIEW RECT
// ============================================================

function setViewRect(
  left,
  top,
  width,
  height
) {

  viewRect.left =
    Number(left) || 0;


  viewRect.top =
    Number(top) || 0;


  viewRect.width =
    Number(width) || 0;


  viewRect.height =
    Number(height) || 0;


  if (
    video &&
    canvas
  ) {

    alignCanvasToVideo(
      true
    );

  }

}


// ============================================================
// GET VIDEO TRANSFORM
// ============================================================

function getVideoTransform() {

  if (!video) {

    return {

      width: 0,

      height: 0,

      scale: 1,

      offsetX: 0,

      offsetY: 0

    };

  }


  const sourceWidth =
    video.videoWidth || 1;


  const sourceHeight =
    video.videoHeight || 1;


  const displayWidth =
    viewRect.width;


  const displayHeight =
    viewRect.height;


  const computedStyle =
    window.getComputedStyle(
      video
    );


  const objectFit =
    computedStyle.objectFit;


  // ==========================================================
  // COVER
  // ==========================================================

  if (
    objectFit === "cover"
  ) {

    const scale =
      Math.max(

        displayWidth /
          sourceWidth,

        displayHeight /
          sourceHeight

      );


    const renderedWidth =
      sourceWidth *
      scale;


    const renderedHeight =
      sourceHeight *
      scale;


    return {

      width:
        displayWidth,

      height:
        displayHeight,

      scale,

      offsetX:
        (
          displayWidth -
          renderedWidth
        ) / 2,

      offsetY:
        (
          displayHeight -
          renderedHeight
        ) / 2

    };

  }


  // ==========================================================
  // CONTAIN
  // ==========================================================

  if (
    objectFit === "contain"
  ) {

    const scale =
      Math.min(

        displayWidth /
          sourceWidth,

        displayHeight /
          sourceHeight

      );


    const renderedWidth =
      sourceWidth *
      scale;


    const renderedHeight =
      sourceHeight *
      scale;


    return {

      width:
        displayWidth,

      height:
        displayHeight,

      scale,

      offsetX:
        (
          displayWidth -
          renderedWidth
        ) / 2,

      offsetY:
        (
          displayHeight -
          renderedHeight
        ) / 2

    };

  }


  // ==========================================================
  // FILL
  // ==========================================================

  return {

    width:
      displayWidth,

    height:
      displayHeight,

    scaleX:
      displayWidth /
      sourceWidth,

    scaleY:
      displayHeight /
      sourceHeight,

    offsetX: 0,

    offsetY: 0

  };

}


// ============================================================
// LANDMARK → DISPLAY COORDINATES
// ============================================================

function landmarkToScreen(
  landmark,
  transform
) {

  const sourceWidth =
    video.videoWidth || 1;


  const sourceHeight =
    video.videoHeight || 1;


  const sourceX =
    landmark.x *
    sourceWidth;


  const sourceY =
    landmark.y *
    sourceHeight;


  let x;

  let y;


  if (
    transform.scale !==
    undefined
  ) {

    x =
      sourceX *
        transform.scale +
      transform.offsetX;


    y =
      sourceY *
        transform.scale +
      transform.offsetY;

  } else {

    x =
      sourceX *
        transform.scaleX +
      transform.offsetX;


    y =
      sourceY *
        transform.scaleY +
      transform.offsetY;

  }


  return {

    x,
    y

  };

}


// ============================================================
// CLONE LANDMARKS
// ============================================================

function cloneLandmarks(
  landmarks
) {

  if (!landmarks) {
    return null;
  }


  return landmarks.map(
    (hand) => {

      return hand.map(
        (point) => {

          return {

            x: point.x,

            y: point.y,

            z: point.z || 0

          };

        }
      );

    }
  );

}


// ============================================================
// SMOOTH LANDMARKS
// ============================================================

function smoothLandmarks() {

  if (!latestLandmarks) {
    return;
  }


  // First detection:
  // immediately show the hand.

  if (
    !displayedLandmarks ||
    firstDetection
  ) {

    displayedLandmarks =
      cloneLandmarks(
        latestLandmarks
      );


    firstDetection =
      false;


    return;

  }


  // If number of detected hands changes,
  // synchronize immediately.

  if (
    displayedLandmarks.length !==
    latestLandmarks.length
  ) {

    displayedLandmarks =
      cloneLandmarks(
        latestLandmarks
      );


    return;

  }


  for (
    let handIndex = 0;
    handIndex < latestLandmarks.length;
    handIndex++
  ) {

    const targetHand =
      latestLandmarks[
        handIndex
      ];


    const currentHand =
      displayedLandmarks[
        handIndex
      ];


    if (
      !targetHand ||
      !currentHand ||
      targetHand.length !==
        currentHand.length
    ) {

      displayedLandmarks =
        cloneLandmarks(
          latestLandmarks
        );


      return;

    }


    for (
      let pointIndex = 0;
      pointIndex < targetHand.length;
      pointIndex++
    ) {

      const target =
        targetHand[
          pointIndex
        ];


      const current =
        currentHand[
          pointIndex
        ];


      current.x +=
        (
          target.x -
          current.x
        ) *
        SMOOTHING_FACTOR;


      current.y +=
        (
          target.y -
          current.y
        ) *
        SMOOTHING_FACTOR;


      current.z +=
        (
          target.z -
          current.z
        ) *
        SMOOTHING_FACTOR;

    }

  }

}


// ============================================================
// DRAW HAND
// ============================================================

function drawHand(
  landmarks,
  transform
) {

  if (
    !ctx ||
    !landmarks ||
    landmarks.length < 21
  ) {

    return;

  }


  const points =
    landmarks.map(
      (landmark) => {

        return landmarkToScreen(
          landmark,
          transform
        );

      }
    );

  const handBounds = points.reduce(
    (bounds, point) => ({
      minX: Math.min(bounds.minX, point.x),
      minY: Math.min(bounds.minY, point.y),
      maxX: Math.max(bounds.maxX, point.x),
      maxY: Math.max(bounds.maxY, point.y)
    }),
    {
      minX: Infinity,
      minY: Infinity,
      maxX: -Infinity,
      maxY: -Infinity
    }
  );
  const handSize = Math.max(
    handBounds.maxX - handBounds.minX,
    handBounds.maxY - handBounds.minY
  );
  const lineWidth = Math.min(4.2, Math.max(2, handSize * 0.012));
  const pointRadius = Math.min(7.5, Math.max(3.5, handSize * 0.023));


  ctx.save();


  // ==========================================================
  // MIRROR
  // ==========================================================

  if (
    videoIsMirrored
  ) {

    ctx.translate(
      transform.width,
      0
    );


    ctx.scale(
      -1,
      1
    );

  }


  // ==========================================================
  // SKELETON
  // ==========================================================

  ctx.beginPath();


  ctx.lineWidth =
    lineWidth;


  ctx.lineCap =
    "round";


  ctx.lineJoin =
    "round";


  ctx.strokeStyle =
    "#00FF66";


  for (
    const connection
    of HAND_CONNECTIONS
  ) {

    const start =
      points[
        connection[0]
      ];


    const end =
      points[
        connection[1]
      ];


    if (
      !start ||
      !end
    ) {

      continue;

    }


    ctx.moveTo(
      start.x,
      start.y
    );


    ctx.lineTo(
      end.x,
      end.y
    );

  }


  ctx.stroke();


  // ==========================================================
  // LANDMARK POINTS
  // ==========================================================

  for (
    let index = 0;
    index < points.length;
    index++
  ) {

    const point =
      points[index];


    if (!point) {
      continue;
    }


    // White outer circle

    ctx.beginPath();


    ctx.arc(
      point.x,
      point.y,
      pointRadius,
      0,
      Math.PI * 2
    );


    ctx.fillStyle =
      "#FFFFFF";


    ctx.fill();


    // Red inner point

    ctx.beginPath();


    ctx.arc(
      point.x,
      point.y,
      pointRadius * 0.58,
      0,
      Math.PI * 2
    );


    ctx.fillStyle =
      "#FF1744";


    ctx.fill();

  }


  ctx.restore();

}


// ============================================================
// CLEAR CANVAS
// ============================================================

function clearCanvas() {

  if (
    !ctx ||
    !canvas
  ) {

    return;

  }


  if (
    viewRect.width <= 0 ||
    viewRect.height <= 0
  ) {

    return;

  }


  ctx.clearRect(
    0,
    0,
    viewRect.width,
    viewRect.height
  );

}


// ============================================================
// DETECT HANDS
// ============================================================

function detectHands(
  timestamp
) {

  if (
    !running ||
    !video ||
    !handLandmarker
  ) {

    return;

  }


  if (
    video.readyState <
    HTMLMediaElement.HAVE_CURRENT_DATA
  ) {

    return;

  }


  if (
    video.videoWidth <= 0 ||
    video.videoHeight <= 0
  ) {

    return;

  }


  // ==========================================================
  // IMPORTANT:
  // Only run MediaPipe every 33ms.
  // ==========================================================

  if (
    timestamp -
      lastDetectionTime <
    detectionInterval
  ) {

    return;

  }


  lastDetectionTime =
    timestamp;


  try {

    const results =
      handLandmarker.detectForVideo(
        video,
        timestamp
      );


    // ========================================================
    // HAND DETECTED
    // ========================================================

    if (
      results &&
      results.landmarks &&
      results.landmarks.length > 0
    ) {

      latestLandmarks =
  cloneLandmarks(
    results.landmarks
  );

noHandFrames =
  0;

lastLabel =
  "HAND_DETECTED";

// ========================================================
// LIVE RECOGNITION FEATURES
// ========================================================
//
// Use the first detected hand.
// The trained Random Forest model expects:
//
// 21 landmarks × 3 values = 63 features
//
// The same normalization is used during dataset collection.
//

const hand =
  results.landmarks[0];

latestFeatures =
  extractLandmarkFeatures(hand);


      // Immediately show first result.

      if (
        !displayedLandmarks
      ) {

        displayedLandmarks =
          cloneLandmarks(
            latestLandmarks
          );


        firstDetection =
          false;

      }


    

// ------------------------------------------------------
// COLLECTION
// ------------------------------------------------------

if (collecting) {

  const now = performance.now();

  // Do not save every video frame.
  // Save approximately one sample every 150 ms.
  if (
    now - lastCollectionTime >=
    COLLECTION_INTERVAL
  ) {

    // We use only the first detected hand
    // for the first version of the model.
    const hand = results.landmarks[0];

    const features =
      extractLandmarkFeatures(hand);

    if (
      features &&
      features.length === 63
    ) {

      collectedSamples.push({
        features: features,
        label: collectionLabel
      });

      lastCollectionTime = now;

      console.log(
        `DeafConnect: ${collectionLabel} sample ` +
        `${collectedSamples.length}/${targetSamples}`
      );

      // ------------------------------------------------
      // COLLECTION COMPLETE
      // ------------------------------------------------

      if (
        collectedSamples.length >=
        targetSamples
      ) {

        collecting = false;

        console.log(
          "DeafConnect: Collection completed."
        );

        console.log(
          "DeafConnect: Total valid samples:",
          collectedSamples.length
        );

        // Automatically download CSV.
        downloadCollectedCSV();
      }
    }
  }
}


      // ------------------------------------------------------
      // LOG
      // ------------------------------------------------------

      if (
        timestamp -
          lastDetectionLogTime >
        1500
      ) {

        lastDetectionLogTime =
          timestamp;


        console.log(
          "DeafConnect: MediaPipe detected",
          results.landmarks.length,
          "hand(s), 21 landmarks per hand."
        );

      }

    }


    // ========================================================
    // NO HAND
    // ========================================================

    else {

  lastLabel =
    null;

  latestFeatures =
    null;

  noHandFrames++;


      if (
        noHandFrames >=
        MAX_NO_HAND_FRAMES
      ) {

        latestLandmarks =
          null;


        displayedLandmarks =
          null;


        firstDetection =
          true;

      }

    }


  } catch (error) {

    console.error(
      "DeafConnect: MediaPipe detection error:",
      error
    );

  }

}


// ============================================================
// MAIN 60 FPS LOOP
// ============================================================
//
// IMPORTANT:
//
// This function schedules ITSELF again.
//
// Previously the detection was called from one function while
// another render loop continued independently. That caused the
// visible hand pattern to remain stuck.
//
// Now every animation frame does:
//
//   1. MediaPipe detection when 33ms elapsed
//   2. smooth landmarks
//   3. draw landmarks
//   4. schedule the next frame
//
// ============================================================

function animationLoop(
  timestamp
) {

  if (!running) {
    return;
  }


  // ==========================================================
  // 1. MediaPipe detection
  // ==========================================================

  detectHands(
    timestamp
  );


  // ==========================================================
  // 2. Smooth latest detection
  // ==========================================================

  if (
    latestLandmarks
  ) {

    smoothLandmarks();

  }


  // ==========================================================
  // 3. Periodically align overlay
  // ==========================================================

  if (
    timestamp -
      lastAlignmentTime >=
    ALIGNMENT_INTERVAL
  ) {

    alignCanvasToVideo();


    lastAlignmentTime =
      timestamp;

  }


  // ==========================================================
  // 4. Clear previous drawing
  // ==========================================================

  clearCanvas();


  // ==========================================================
  // 5. Draw current landmarks
  // ==========================================================

  if (
    displayedLandmarks &&
    displayedLandmarks.length > 0
  ) {

    const transform =
      getVideoTransform();


    for (
      const hand
      of displayedLandmarks
    ) {

      drawHand(
        hand,
        transform
      );

    }

  }


  // ==========================================================
  // 6. MOST IMPORTANT:
  // Schedule the next frame.
  // ==========================================================

  animationFrameId =
    requestAnimationFrame(
      animationLoop
    );

}


// ============================================================
// START
// ============================================================

async function start() {

  if (running) {

    return true;

  }


  console.log(
    "DeafConnect: START requested."
  );


  try {

    // --------------------------------------------------------
    // MediaPipe
    // --------------------------------------------------------

    const initialized =
      await initializeMediaPipe();


    if (!initialized) {

      return false;

    }


    // --------------------------------------------------------
    // Flutter video
    // --------------------------------------------------------

    video =
      await waitForFlutterCameraVideo();


    if (!video) {

      return false;

    }

    video.playsInline = true;
    video.muted = true;
    video.autoplay = true;
    video.setAttribute("playsinline", "true");
    video.setAttribute("muted", "true");


    // --------------------------------------------------------
    // Mirror
    // --------------------------------------------------------

    updateCameraMirror();


    // --------------------------------------------------------
    // Canvas
    // --------------------------------------------------------

    createOverlayCanvas();


    // --------------------------------------------------------
    // Reset tracking
    // --------------------------------------------------------

    latestLandmarks =
      null;


    displayedLandmarks =
      null;


    firstDetection =
      true;


    noHandFrames =
      0;


    lastDetectionTime =
      0;


    lastDetectionLogTime =
      0;


    lastAlignmentTime =
      0;


    lastCanvasRect.left =
      -1;


    lastCanvasRect.top =
      -1;


    lastCanvasRect.width =
      -1;


    lastCanvasRect.height =
      -1;


    // --------------------------------------------------------
    // Start
    // --------------------------------------------------------

    running =
      true;


    alignCanvasToVideo(
      true
    );


    canvas.style.display =
      "block";


    // --------------------------------------------------------
    // START ONE SINGLE LOOP
    // --------------------------------------------------------

    animationFrameId =
      requestAnimationFrame(
        animationLoop
      );


    console.log(
      "DeafConnect: MediaPipe detection started."
    );


    console.log(
      "DeafConnect: Smooth 60 FPS landmark rendering enabled."
    );


    console.log(
      "DeafConnect: MediaPipe detection interval:",
      detectionInterval,
      "ms"
    );


    return true;


  } catch (error) {

    console.error(
      "DeafConnect: MediaPipe start error:",
      error
    );


    running =
      false;


    if (
      animationFrameId
    ) {

      cancelAnimationFrame(
        animationFrameId
      );


      animationFrameId =
        null;

    }


    if (canvas) {

      canvas.style.display =
        "none";

    }


    return false;

  }

}


// ============================================================
// STOP
// ============================================================

function stop() {

  running =
    false;


  if (
    animationFrameId
  ) {

    cancelAnimationFrame(
      animationFrameId
    );


    animationFrameId =
      null;

  }


  latestLandmarks =
  null;

  latestFeatures =
  null;

  displayedLandmarks =
  null;


  firstDetection =
    true;


  noHandFrames =
    0;


  if (
    ctx &&
    canvas
  ) {

    ctx.clearRect(
      0,
      0,
      canvas.width,
      canvas.height
    );

  }


  if (canvas) {

    canvas.style.display =
      "none";

  }


  lastLabel =
    null;


  console.log(
    "DeafConnect: MediaPipe stopped."
  );


  return true;

}


// ============================================================
// HIDE
// ============================================================

function hide() {

  if (canvas) {

    canvas.style.display =
      "none";

  }

}


// ============================================================
// SWITCH CAMERA
// ============================================================

async function switchCamera() {

  stop();


  await new Promise((resolve) => {

    setTimeout(
      resolve,
      300
    );

  });


  video =
    findFlutterCameraVideo();


  if (!video) {

    return false;

  }


  return start();

}

// ============================================================
// EXTRACT 21 LANDMARKS INTO 63 FEATURES
// ============================================================

function extractLandmarkFeatures(landmarks) {
  if (!landmarks || landmarks.length !== 21) {
    return null;
  }

  // Landmark 0 is the wrist.
  const wrist = landmarks[0];

  const relativePoints = landmarks.map((point) => {
    return {
      x: point.x - wrist.x,
      y: point.y - wrist.y,
      z: point.z || 0
    };
  });

  // Find the largest distance from the wrist.
  let maxDistance = 0;

  for (const point of relativePoints) {
    const distance = Math.sqrt(
      point.x * point.x +
      point.y * point.y +
      point.z * point.z
    );

    if (distance > maxDistance) {
      maxDistance = distance;
    }
  }

  // Avoid division by zero.
  if (maxDistance === 0) {
    maxDistance = 1;
  }

  // Create 63 values:
  // 21 landmarks × X,Y,Z
  const features = [];

  for (const point of relativePoints) {
    features.push(point.x / maxDistance);
    features.push(point.y / maxDistance);
    features.push(point.z / maxDistance);
  }

  return features;
}
// ============================================================
// DOWNLOAD CSV DATASET
// ============================================================

function downloadCollectedCSV() {
  if (collectedSamples.length === 0) {
    console.warn(
      "DeafConnect: No samples available for CSV."
    );
    return;
  }

  const headers = [];

  // x0,y0,z0 ... x20,y20,z20
  for (let i = 0; i < 21; i++) {
    headers.push(`x${i}`);
    headers.push(`y${i}`);
    headers.push(`z${i}`);
  }

  headers.push("label");

  const rows = [];

  // Header row.
  rows.push(headers.join(","));

  // Data rows.
  for (const sample of collectedSamples) {
    const row = [];

    for (const value of sample.features) {
      row.push(Number(value).toFixed(6));
    }

    row.push(sample.label);

    rows.push(row.join(","));
  }

  const csv = rows.join("\n");

  const blob = new Blob(
    [csv],
    {
      type: "text/csv;charset=utf-8;"
    }
  );

  const url = URL.createObjectURL(blob);

  const link = document.createElement("a");

  link.href = url;

  link.download =
    collectionLabel.toLowerCase() +
    "_landmarks.csv";

  document.body.appendChild(link);

  link.click();

  document.body.removeChild(link);

  URL.revokeObjectURL(url);

  console.log(
    "DeafConnect: CSV downloaded successfully."
  );

  console.log(
    "DeafConnect: Samples:",
    collectedSamples.length
  );

  console.log(
    "DeafConnect: File:",
    collectionLabel.toLowerCase() +
    "_landmarks.csv"
  );
}

// ============================================================
// SAMPLE COLLECTION
// ============================================================

function startHelloCollection(
  label = "HELLO",
  target = 100
) {
  const allowedLabels = [
    "HELLO",
    "THANK_YOU",
    "NO",
    "YES",
    "HELP"
  ];

  const selectedLabel =
    String(label).toUpperCase();

  if (!allowedLabels.includes(selectedLabel)) {
    console.error(
      "DeafConnect: Invalid collection label:",
      selectedLabel
    );

    return false;
  }

  collectionLabel = selectedLabel;

  targetSamples =
    Number(target) || 100;

  collectedSamples = [];

  collecting = true;

  lastCollectionTime = 0;

  console.log(
    `DeafConnect: Starting ${collectionLabel} collection.`
  );

  console.log(
    "DeafConnect: Target samples:",
    targetSamples
  );

  return true;
}

function stopHelloCollection() {
  collecting = false;
  lastCollectionTime = 0;

  console.log(
    "DeafConnect: Collection stopped."
  );

  return true;
}

function getSampleCount() {
  return collectedSamples.length;
}

function getTargetSamples() {
  return targetSamples;
}

function isCollecting() {
  return collecting;
}

function getLatestFeatures() {
  if (
    !latestFeatures ||
    latestFeatures.length !== 63
  ) {
    return null;
  }

  return latestFeatures;
}

function getLastLabel() {
  return lastLabel;
}

// ============================================================
// PUBLIC DART API
// ============================================================

window.deafConnectWebCamera = {

  start,

  stop,

  hide,

  switchCamera,

  setViewRect,

  startHelloCollection,

  stopHelloCollection,

  getSampleCount,

  getTargetSamples,

  isCollecting,

  getLastLabel,

  getLatestFeatures

};


// ============================================================
// LOADED
// ============================================================

console.log(
  "DeafConnect web_camera.js loaded successfully."
);


console.log(
  "DeafConnect: Using Flutter's existing camera video."
);


console.log(
  "DeafConnect: Smooth landmark renderer ready."
);


// ============================================================
// AUTOMATIC START
// ============================================================

let autoStartAttempts =
  0;


const autoStartTimer =
  setInterval(

    async () => {

      if (
        running ||
        initializing
      ) {

        return;

      }


      const detectedVideo =
        findFlutterCameraVideo();


      if (!detectedVideo) {

        autoStartAttempts++;


        if (
          autoStartAttempts >
          120
        ) {

          console.warn(
            "DeafConnect: Automatic start timed out."
          );


          clearInterval(
            autoStartTimer
          );

        }


        return;

      }


      console.log(
        "DeafConnect: Camera video detected. Auto-starting MediaPipe..."
      );


      const success =
        await start();


      if (success) {

        clearInterval(
          autoStartTimer
        );

      }

    },

    500

  );


// ============================================================
// RESIZE
// ============================================================

window.addEventListener(
  "resize",
  () => {

    if (!running) {
      return;
    }


    lastAlignmentTime =
      0;


    alignCanvasToVideo(
      true
    );

  }
);


// ============================================================
// SCROLL
// ============================================================

window.addEventListener(
  "scroll",
  () => {

    if (!running) {
      return;
    }


    lastAlignmentTime =
      0;


    alignCanvasToVideo(
      true
    );

  },
  true
);


// ============================================================
// PERIODIC POSITION CORRECTION
// ============================================================

setInterval(
  () => {

    if (
      running &&
      video &&
      canvas
    ) {

      alignCanvasToVideo();

    }

  },
  ALIGNMENT_INTERVAL
);


// ============================================================
// END
// ============================================================