import pandas as pd

excel = pd.read_excel('./shifts.xlsx')
matrix_form = excel.iloc[:, 1:].to_numpy()

def convert(row: list[str]) -> list[int]:
    repr = []
    for elem in row:
        val: int = -1
        match elem:
            case 'M': val = 1
            case 'A': val = 2
            case 'N': val = 3
            case 'F': val = 0
        
        repr.append(val)

    return repr

sol = []
for row in matrix_form:
    sol.append(convert(row))

print(sol)

