"""Train the bias-free 784 -> 32 -> 10 MNIST model. NumPy, CPU, Adam, fixed split/seed."""
import hashlib
from pathlib import Path
import os
os.environ["OPENBLAS_NUM_THREADS"] = "2"
import numpy as np

BASE = Path(__file__).resolve().parent
DATA = BASE / "cache/mnist.npz"
DIGEST = "731c5ac602752760c8e48fbffcf8c3b850d9dc2a2aedcf2cc48468fc17b673d1"
SEED = 38210
FIT = 58976  # the last 1024 training samples are reserved for calibration

def load_data():
    if hashlib.sha256(DATA.read_bytes()).hexdigest() != DIGEST:
        raise ValueError("MNIST dataset SHA-256 mismatch")
    return np.load(DATA, allow_pickle=False)

def train():
    with load_data() as data:
        x = data["x_train"].reshape(-1,784)[:FIT]
        y = data["y_train"][:FIT]
    rng = np.random.default_rng(SEED)
    w1 = (rng.normal(size=(784,32))*np.sqrt(2/784)).astype("f4")
    w2 = (rng.normal(size=(32,10))*np.sqrt(2/32)).astype("f4")
    params = [w1,w2]
    m, v = [np.zeros_like(w) for w in params], [np.zeros_like(w) for w in params]
    t = 0
    history = ["epoch,mean_training_cross_entropy"]
    for epoch in range(14):
        loss = 0.
        order = rng.permutation(len(x))
        for pos in range(0,len(x),256):
            batch = order[pos:pos+256]
            a = x[batch].astype("f4") / 255
            h = np.maximum(a@w1, 0)
            z = h@w2
            z -= z.max(1,keepdims=True)
            prob = np.exp(z)
            prob /= prob.sum(1,keepdims=True)
            idx = np.arange(len(batch))
            loss -= np.log(np.maximum(prob[idx, y[batch]], np.float32(1.e-20))).sum(dtype=np.float64)
            prob[idx,y[batch]] -= 1
            prob /= len(batch)
            grads = [a.T @ ((prob @ w2.T)*(h>0)), h.T @ prob]
            t += 1
            rate = 0.0025 * (0.3 ** (epoch/13))
            for i,(w,g) in enumerate(zip(params,grads)):
                m[i] *= 0.9
                m[i] += 0.1*g
                v[i] *= 0.999
                v[i] += 0.001*g*g
                w -= rate * (m[i]/(1-0.9**t)) / (np.sqrt(v[i]/(1-0.999**t))+1.e-8)
        history.append(f"{epoch+1},{loss/len(x):.8f}")
        print(history[-1],flush=True)
    np.savez_compressed(BASE/"weights.npz",w1=w1,w2=w2)
    (BASE/"training.csv").write_text("\n".join(history)+"\n")

if __name__ == "__main__":
    train()
