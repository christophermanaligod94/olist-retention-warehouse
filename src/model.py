import os
import numpy as np
import pandas as pd
from sqlalchemy import create_engine
from dotenv import load_dotenv
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import HistGradientBoostingClassifier
from sklearn.metrics import average_precision_score, roc_auc_score

load_dotenv()
engine = create_engine(os.environ["DB_URL"])
df = pd.read_sql(open("sql/05_first_orders.sql").read(), engine)

features = ["items_total", "freight_total", "payment_total", "delay_days", "is_late", "review_score"]
cut = pd.Timestamp("2017-10-21")
train = df[df["purchased_at"] <= cut - pd.Timedelta(days=180)]
test = df[df["purchased_at"] > cut]
med = train[features].median()
Xtr, Xte = train[features].fillna(med), test[features].fillna(med)
ytr, yte = train["repeat_180d"], test["repeat_180d"]

def lift(y, score, frac):
    k = int(len(y) * frac)
    idx = np.argsort(-np.asarray(score))[:k]
    return np.asarray(y)[idx].sum() / np.asarray(y).sum()

models = {
    "logistic": make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000, class_weight="balanced")),
    "gradient_boosting": HistGradientBoostingClassifier(random_state=42),
}
print("test repeat rate:", round(yte.mean(), 4))
for name, m in models.items():
    m.fit(Xtr, ytr)
    p = m.predict_proba(Xte)[:, 1]
    print(name, "ROC-AUC", round(roc_auc_score(yte, p), 3),
          "PR-AUC", round(average_precision_score(yte, p), 3),
          "captured in top 20%:", round(lift(yte, p, 0.2), 3))