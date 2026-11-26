(function () {
  console.log("DeafConnect MediaPipe script loaded");

  let overlayCanvas = null;
  let overlayContext = null;
  let lastVideo = null;
  let detecting = false;

  function createOverlay(video) {
    if (overlayCanvas && lastVideo === video) {
      return;
    }

    lastVideo = video;

    overlayCanvas = document.createElement("canvas");
    overlayCanvas.id = "deafconnect-landmark-overlay";

    overlayCanvas.style.position = "absolute";
    overlayCanvas.style.pointerEvents = "none";
    overlayCanvas.style.zIndex = "9999";

    document.body.appendChild(overlayCanvas);

    overlayContext = overlayCanvas.getContext("2d");

    console.log("Landmark overlay created");
  }

  function positionOverlay(video) {
    if (!overlayCanvas) return;

    const rect = video.getBoundingClientRect();

    overlayCanvas.width = video.videoWidth || rect.width;
    overlayCanvas.height = video.videoHeight || rect.height;

    overlayCanvas.style.left = rect.left + "px";
    overlayCanvas.style.top = rect.top + "px";
    overlayCanvas.style.width = rect.width + "px";
    overlayCanvas.style.height = rect.height + "px";
  }

  function drawLandmarks(result) {
    if (!overlayContext || !overlayCanvas) return;

    overlayContext.clearRect(
      0,
      0,
      overlayCanvas.width,
      overlayCanvas.height
    );

    if (!result || !result.landmarks) {
      return;
    }

    for (const hand of result.landmarks) {
      // Draw connections
      const connections = [
        [0, 1], [1, 2], [2, 3], [3, 4],
        [0, 5], [5, 6], [6, 7], [7, 8],
        [5, 9], [9, 10], [10, 11], [11, 12],
        [9, 13], [13, 14], [14, 15], [15, 16],
        [13, 17], [17, 18], [18, 19], [19, 20],
        [0, 17]
      ];

      overlayContext.lineWidth = 3;
      overlayContext.strokeStyle = "#00ff00";

      for (const connection of connections) {
        const start = hand[connection[0]];
        const end = hand[connection[1]];

        overlayContext.beginPath();
        overlayContext.moveTo(
          start.x * overlayCanvas.width,
          start.y * overlayCanvas.height
        );
        overlayContext.lineTo(
          end.x * overlayCanvas.width,
          end.y * overlayCanvas.height
        );
        overlayContext.stroke();
      }

      // Draw 21 landmarks
      for (const landmark of hand) {
        const x = landmark.x * overlayCanvas.width;
        const y = landmark.y * overlayCanvas.height;

        overlayContext.beginPath();
        overlayContext.arc(x, y, 6, 0, 2 * Math.PI);

        overlayContext.fillStyle = "#ff0000";
        overlayContext.fill();
      }
    }
  }

  async function startDetection() {
    if (detecting) return;

    detecting = true;

    console.log("Waiting for camera video...");

    while (detecting) {
      const mediaPipe = window.deafConnectMediaPipe;

      if (!mediaPipe || !mediaPipe.handLandmarker) {
        await new Promise(resolve => setTimeout(resolve, 500));
        continue;
      }

      const video = document.querySelector("video");

      if (!video) {
        await new Promise(resolve => setTimeout(resolve, 500));
        continue;
      }

      if (video.readyState < 2) {
        await new Promise(resolve => setTimeout(resolve, 300));
        continue;
      }

      createOverlay(video);
      positionOverlay(video);

      try {
        const timestamp = performance.now();

        const result =
          mediaPipe.handLandmarker.detectForVideo(
            video,
            timestamp
          );

        drawLandmarks(result);
      } catch (error) {
        console.error("MediaPipe detection error:", error);
      }

      await new Promise(resolve => setTimeout(resolve, 50));
    }
  }

  async function initializeMediaPipe() {
    try {
      while (
        !window.deafConnectMediaPipe ||
        !window.deafConnectMediaPipe.initialize
      ) {
        await new Promise(resolve => setTimeout(resolve, 500));
      }

      console.log("Initializing MediaPipe...");

      await window.deafConnectMediaPipe.initialize();

      console.log("MediaPipe initialized successfully");

      startDetection();
    } catch (error) {
      console.error("MediaPipe initialization failed:", error);
    }
  }

  window.addEventListener("load", function () {
    initializeMediaPipe();
  });

})();