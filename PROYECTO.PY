import pandas as pd
import matplotlib.pyplot as plt
from sklearn.feature_selection import mutual_info_regression

df = pd.read_excel("wine.xlsx")
df.columns = df.columns.str.replace('.', '_').str.replace(' ', '_').str.lower()
df = df.drop_duplicates()

df = df.rename(columns={'calidad_(1_-_10)': 'quality'})

X = df.drop('quality', axis=1)
y = df['quality']

mi_scores = mutual_info_regression(X, y, random_state=42)
mi_series = pd.Series(mi_scores, index=X.columns)
mi_series = mi_series.sort_values(ascending=False)

print("Puntajes de Información Mutua:\n", mi_series)

plt.figure(figsize=(10, 6))

plt.barh(mi_series.index, mi_series.values, color='skyblue')

plt.title('Información Mutua entre Variables y Calidad')
plt.xlabel('Información Mutua (Nats)')
plt.ylabel('Variables')

plt.gca().invert_yaxis() 

plt.tight_layout()
plt.show()