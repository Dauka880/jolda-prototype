import 'pose_frame.dart';

/// Связи для рисования скелета (индексы единой схемы).
const List<List<int>> skeletonConnections = [
  [Lm.leftShoulder, Lm.rightShoulder],
  [Lm.leftShoulder, Lm.leftElbow],
  [Lm.leftElbow, Lm.leftWrist],
  [Lm.rightShoulder, Lm.rightElbow],
  [Lm.rightElbow, Lm.rightWrist],
  [Lm.leftShoulder, Lm.leftHip],
  [Lm.rightShoulder, Lm.rightHip],
  [Lm.leftHip, Lm.rightHip],
  [Lm.leftHip, Lm.leftKnee],
  [Lm.leftKnee, Lm.leftAnkle],
  [Lm.rightHip, Lm.rightKnee],
  [Lm.rightKnee, Lm.rightAnkle],
];
