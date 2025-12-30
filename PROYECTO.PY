import pandas as pd
import matplotlib.pyplot as plt
# import seaborn as sns  <-- COMENTA O BORRA ESTA LÍNEA
from sklearn.feature_selection import mutual_info_regression
# 1. Carga y Limpieza
df = pd.read_excel("wine.xlsx")
df.columns = df.columns.str.replace('.', '_').str.replace(' ', '_').str.lower()
df = df.drop_duplicates()

# 2. Separación de Variables
X = df.drop('quality', axis=1)
y = df['quality']

# 3. Cálculo de Información Mutua
# Usamos mutual_info_regression porque detecta relaciones no lineales de cualquier tipo
# random_state asegura reproducibilidad
mi_scores = mutual_info_regression(X, y, random_state=42)

# Organizar resultados en una Serie ordenada
mi_series = pd.Series(mi_scores, index=X.columns)
mi_series = mi_series.sort_values(ascending=False)

print("Puntajes de Información Mutua:\n", mi_series)

# 4. Graficar con Matplotlib puro (sin seaborn)
plt.figure(figsize=(10, 6))

# Usamos barh (gráfico de barras horizontales) de matplotlib
# color='skyblue' es un color fijo, ya que las paletas complejas son de seaborn
plt.barh(mi_series.index, mi_series.values, color='skyblue')

plt.title('Información Mutua entre Variables y Calidad')
plt.xlabel('Información Mutua (Nats)')
plt.ylabel('Variables')

# Invertir eje Y para que la más importante salga arriba (opcional, estética)
plt.gca().invert_yaxis() 

plt.tight_layout()
plt.show()