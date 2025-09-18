import cv2
import mediapipe as mp
import time

# Mediapipe setup
mp_pose = mp.solutions.pose
pose = mp_pose.Pose()
mp_drawing = mp.solutions.drawing_utils

cap = cv2.VideoCapture("vertjump.mp4")

in_air = False
takeoff_time = None
landing_time = None
flight_time = None
jump_height = None

while cap.isOpened():
    ret, frame = cap.read()
    if not ret:
        break

    # Convert to RGB
    image = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    results = pose.process(image)

    if results.pose_landmarks:
        landmarks = results.pose_landmarks.landmark

        # Track hip Y-coordinate (normalized)
        hip_y = landmarks[mp_pose.PoseLandmark.LEFT_HIP.value].y

        # Detect takeoff
        if hip_y < 0.45 and not in_air:  # threshold, adjust if needed
            in_air = True
            takeoff_time = time.time()
            print("Takeoff detected!")

        # Detect landing
        elif hip_y > 0.55 and in_air:  # threshold, adjust if needed
            in_air = False
            landing_time = time.time()
            flight_time = landing_time - takeoff_time

            # Calculate jump height
            g = 9.81  # gravity (m/s^2)
            jump_height = (g * (flight_time ** 2)) / 8

            print(f"\n--- Vertical Jump Analysis ---")
            print(f"Flight Time: {flight_time:.2f} sec")
            print(f"Jump Height: {jump_height*100:.2f} cm")  # convert to cm
            break  # stop after one jump

    # Draw pose landmarks
    mp_drawing.draw_landmarks(frame, results.pose_landmarks, mp_pose.POSE_CONNECTIONS)

    cv2.imshow('Vertical Jump Analysis', frame)
    if cv2.waitKey(10) & 0xFF == ord('q'):
        break

cap.release()
cv2.destroyAllWindows()
