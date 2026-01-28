from fastapi import FastAPI
from pydantic import BaseModel
import base64
import io
from PIL import Image
import numpy as np
from ultralytics import YOLO
import json

app = FastAPI()

model = YOLO("models/yolov8n.pt")  # or your custom model

class ImageRequest(BaseModel):
    image_base64: str

@app.post("/infer")
def infer(req: ImageRequest):
    # Decode base64
    image_bytes = base64.b64decode(req.image_base64)
    image = Image.open(io.BytesIO(image_bytes)).convert("RGB")

    # Convert to numpy
    img_array = np.array(image)

    # Run YOLO
    results = model(img_array)

    detections = []
    for r in results:
        for box in r.boxes:
            detections.append({
                "class_id": int(box.cls),
                "confidence": float(box.conf),
                "bbox": box.xyxy[0].tolist()  # [x1, y1, x2, y2]
            })

    return {
        "detections": detections
    }

