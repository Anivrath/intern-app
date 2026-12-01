import joblib
from sklearn.linear_model import LinearRegression

# Training data: y = 2x + 1
X = [[1], [2], [3], [4], [5], [6], [7], [8]]
y = [3, 5, 7, 9, 11, 13, 15, 17]

model = LinearRegression().fit(X, y)
joblib.dump(model, "model.joblib")   # saves the trained model to a file
print(model.predict([[10]]))         # should print about [21.]
