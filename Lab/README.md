# Spring-Loaded_vs_Sleeve_Knee_Brace

MATLAB workflows and raw data for a single-participant biomechanics lab comparing a spring-loaded knee brace (Brace 1), a sleeve brace (Brace 2), and no brace during balance and squat tasks. Scripts process force-plate and kinematic exports, generate resultant vectors, and plot stability, mobility, and peak forces.

## Repository Layout
- `Data/Force_Plate_Data_Processing.m` – builds a nested struct from force-plate CSVs, computes resultant force/moment/CoP vectors per trial, averages across three trials for each brace/activity, and saves comparison plots to `Figures/`.
- `Data/KneeAngles.m` – reads knee flexion angles (column 33) from VICON exports, tolerates missing trials, and plots bar charts of knee ROM/stability for dynamic, static, and balance tasks.
- `Data/KneeForce.m` – reads axial knee force (column 59) from the same exports, takes absolute values, and plots average peak axial knee force per brace for each task.
- `Data/` folders (`Force_Plate_Data`, `Exported_AnglesMomentsForces`, `Exported_ForcePlate`, etc.) – raw CSVs referenced by the scripts; file lists in the angle/force scripts can be updated if filenames change.
- `Spring Loaded Technology Knee Brace Compared to Sleeve Knee Brace.pdf` – five-page report with study context, methods, results, and references.

## How to Run
1. Open MATLAB in `Lab/`.
2. Ensure the CSV exports remain in `Data/Force_Plate_Data` (force plate) and alongside the angle/force scripts (joint data). The force-plate script relies on the `dir` order of files (Brace1: 1–9, Brace2: 10–18, NoBrace: 19–27, Static: 28–29); keep that ordering intact.
3. Run the scripts individually:
   - `Data/Force_Plate_Data_Processing.m` (produces `Figures/*.emf`).
   - `Data/KneeAngles.m`.
   - `Data/KneeForce.m`.
4. Adjust the filename lists in `KneeAngles.m` and `KneeForce.m` if you add or rename trials; missing entries can be left as `''`.

## Key Methods (from report)
- Participant: single 22-year-old male (1.76 m, 63.6 kg).
- Tasks: three trials each of single-leg balance (10 s, eyes closed), static squat hold (~90° knee flexion, 10 s), and three dynamic squats.
- Instrumentation: VICON motion capture (200 Hz for kinematics; angles/forces exported by Plug-in Gait), Kistler force plate at 2000 Hz; analysis in MATLAB R2022a.

## Notable Results (report + scripts)
- Stability: Brace 1 consistently showed the lowest knee flexion-angle variance (static, dynamic, balance), indicating greater stability; Brace 2 and no brace were similar.
- Mobility: Brace 1 reduced knee ROM by ~10° vs no brace in dynamic squats; Brace 2 slightly increased mobility relative to no brace.
- Ground reaction force: During dynamic squats, peak resultant GRF averaged ~267 N (Brace 1), ~245 N (Brace 2), ~215 N (no brace); both braces lowered GRF in static squats.
- Center of pressure (balance): Average resultant CoP deviation was smallest with Brace 1 (~11 mm), larger with Brace 2 (~17 mm), and largest with no brace (~20 mm).
- Participant survey: Brace 2 preferred for comfort/ease of use (33/40) over Brace 1 (29/40); Brace 1 felt more secure but heavier and costlier.

## Notes and Caveats
- Force-plate processing uses `dir` ordering to map files to brace/trial labels; if filenames change, update the indexing logic to avoid mislabeling.
- `Force_Plate_Data_Processing.m` calls the nested trial data using `trialNum` inside an averaging loop; if you expand the script, ensure the intended trial index is used for each activity before computing resultants.
- Scripts assume MATLAB toolboxes available in R2022a; figures save as EMF for downstream use in reports.
