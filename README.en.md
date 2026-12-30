<div align="center">

<a href="./README.md">🇹🇷 Türkçe</a> | <b>🇬🇧 English</b>

</div>

# Istanbul House Prices – Pattern Recognition Classification (MATLAB)

A pattern recognition application with k-fold cross-validation that predicts whether a house in Istanbul is **cheap (Class 1)** or **expensive (Class 2)** based on its **square footage** and **number of rooms**.

## Data

`data/istanbul-ev-fiyatlari.csv` — approximately 25,000 listings. Columns used:

| Column       | Description          | Role    |
|--------------|----------------------|---------|
| `Fiyat`      | Listing price (TRY)  | Label   |
| `Metrekare`  | Gross area (m²)      | Feature |
| `Oda_Sayisi` | Number of rooms      | Feature |

> **Note:** The dataset file (`data/istanbul-ev-fiyatlari.csv`) is not included in this repository. Before running the code, place the CSV file (containing `Fiyat`, `Metrekare`, and `Oda_Sayisi` columns) inside the `data/` folder.

Labeling: `Fiyat <= threshold` → Class 1 (cheap), `Fiyat > threshold` → Class 2 (expensive).
The threshold defaults to **4,000,000 TRY** and can be changed in `AnaKod.m`.

## Requirements

- MATLAB (developed with R2024b)
- Statistics and Machine Learning Toolbox (`cvpartition`, `pca`, `fitcsvm`, `fitcknn`)

## Usage

1. Download or clone the repository.
2. Place the dataset file at `data/istanbul-ev-fiyatlari.csv`.
3. Set the project folder as the **Current Folder** in MATLAB.
4. Open `AnaKod.m` and click **Run** (F5).

Results are printed to the **Command Window**. Folder paths are resolved automatically, so no manual path edits are needed.

## Configuration (`AnaKod.m`)

| Parameter                      | Default    | Description                                  |
|--------------------------------|------------|----------------------------------------------|
| `CapDogYontem.testYuzdesi`     | `20`       | Test ratio → k = 100 / 20 = 5 folds          |
| `CapDogYontem.sinir`           | `4000000`  | Cheap/expensive threshold (TRY)              |
| `CapDogYontem.tohum`           | `42`       | Random seed (reproducible results)           |
| `oznitelikYontem.isim`         | `'DAA'`    | PCA-based projection                         |
| `oznitelikYontem.boyut`        | `2`        | Projection dimension                         |
| `siniflandirmaYontem.isim`     | `'SVM'`    | `'SVM'`, `'Bayes'`, or `'kNN'`               |
| `siniflandirmaYontem.izdusum`  | `'linear'` | SVM kernel: `'linear'` or `'rbf'`            |

## File Structure and Flow

```
istanbul-ev-fiyat-siniflandirma/
├── AnaKod.m                    # Main script: config, fold loop, result report
├── CaprazDogrulama.m           # CSV loading, labeling, stratified k-fold, .mat saving
├── OznitelikCikarimi.m         # PCA projection
├── Siniflandirma.m             # SVM / Bayes / k-NN training and prediction
├── BayesSiniflandirici.m       # Gaussian Bayes decision rule
├── KarmasiklikMatrisi.m        # Confusion matrix from predictions
├── PerformansDegerlendirme.m   # Accuracy, Recall, Specificity, Precision, F1 (+ macro/micro/weighted)
├── README.md
├── README.en.md
└── data/
    └── istanbul-ev-fiyatlari.csv  # (not included in repository)
```

```mermaid
flowchart LR
    A[AnaKod.m] --> B[CaprazDogrulama.m]
    B -->|"k Egitim/Test .mat files"| C[OznitelikCikarimi.m]
    C --> D[Siniflandirma.m]
    D -.->|"isim = Bayes"| E[BayesSiniflandirici.m]
    D --> F[KarmasiklikMatrisi.m]
    F --> G[PerformansDegerlendirme.m]
    G --> H[Command Window report]
```

### Data Structure

Data is passed between functions as **cell arrays**:

- `Egitim{c,i}` → the i-th training sample of class c, a `2x1` vector `[Metrekare; Oda_Sayisi]`
- `Test{c,i}` → the i-th test sample with true class c
- Because class sample counts differ, trailing cells in the shorter row are empty (`[]`); all functions skip empty cells.
- Classification output `K(c,i)` = predicted class for `Test{c,i}` (`0` for empty cells).

## Sample Results

A run with the 4,000,000 TRY threshold, linear SVM, and 5-fold cross-validation:

| True \ Predicted | Class 1 | Class 2 |
|------------------|--------:|--------:|
| **Class 1**      | 20534   | 223     |
| **Class 2**      | 3509    | 889     |

| Metric         | Class 1 | Class 2 |
|----------------|--------:|--------:|
| Recall         | 98.93%  | 20.21%  |
| Precision      | 85.41%  | 79.95%  |
| F1-Score       | 91.67%  | 32.27%  |

Overall accuracy (micro F1): **85.16%** · Macro F1: **61.97%**

> Because splits are randomized, results may vary slightly between runs.

## Known Limitations

- **Most expensive houses are missed.** Recall for Class 2 is low (~20%). Area and room count alone do not capture the primary price drivers (district, building age, floor, etc.), and the classes are imbalanced. Therefore overall accuracy alone is misleading; macro F1 should be examined.
- **`DAA` is actually PCA.** Projecting 2 features onto 2 dimensions only rotates the axes without reducing dimensionality. True linear discriminant analysis (LDA) can be added in the future.
- `OVY` / `AOVY` options remain as placeholders in the template and are not implemented.
- Data is used raw without outlier removal.
