  function extractFeatures(landmarks) {
    if (!landmarks || landmarks.length !== 21) {
      return null;
    }

    const wrist = landmarks[0];

    const features = [];

    landmarks.forEach((point) => {
      features.push(point.x - wrist.x);
      features.push(point.y - wrist.y);
      features.push(point.z - wrist.z);
    });

    return features;
  }