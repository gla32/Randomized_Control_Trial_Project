# Simple Instructions to Run the Analysis

**Complete Education RCT Impact Evaluation in 2 Simple Steps!**

---

## 🚀 Quick Start (2 Steps Only!)

### Step 1: Install Packages (First Time Only)

Open R or RStudio and run:

```r
source("00_install_packages.R")
```

**Wait for:** `SUCCESS! All packages installed and loaded correctly.`

### Step 2: Run Complete Analysis

```r
source("00_run_all.R")
```

**That's it!** ✅ 

The analysis will:
- Clean and merge data
- Run balance checks
- Perform regressions  
- Create visualizations
- Generate HTML report

**Time:** ~5-10 minutes

**Output:** `03_report/Final_Report.html`

---

## 📖 Detailed Instructions by Platform

### Option A: Using RStudio (Easiest)

1. **Open RStudio**

2. **Open the project**
   - `File` → `Open Project...`
   - Navigate to `pre_doc` folder
   - Or use `Session` → `Set Working Directory` → `Choose Directory...`

3. **Install packages** (first time only)
   ```r
   source("00_install_packages.R")
   ```

4. **Run the analysis**
   ```r
   source("00_run_all.R")
   ```

5. **View the report**
   ```r
   browseURL("03_report/Final_Report.html")
   ```

**Done!** 🎉

---

### Option B: Using Terminal/Command Line

**Step 1: Navigate to project**
```bash
cd /path/to/pre_doc
```

**Step 2: Install packages** (first time only)
```bash
Rscript 00_install_packages.R
```

**Step 3: Run analysis**
```bash
Rscript 00_run_all.R
```

**Step 4: View report**
```bash
open 03_report/Final_Report.html          # macOS
xdg-open 03_report/Final_Report.html      # Linux  
start 03_report/Final_Report.html         # Windows
```

---

### Option C: Using VS Code

1. **Open folder**: `File` → `Open Folder...` → Select `pre_doc`

2. **Open terminal**: `` Ctrl+` `` (or `Terminal` → `New Terminal`)

3. **Start R in terminal**:
   ```bash
   R
   ```

4. **In R, run**:
   ```r
   source("00_install_packages.R")  # First time
   source("00_run_all.R")           # Run analysis
   q()                              # Exit R when done
   ```

---

## 🔄 To Start Fresh (Reset Everything)

**Remove all generated files:**

```r
source("00_reset_and_cleanup.R")
```

Or in terminal:
```bash
./reset_project.sh
```

Then re-run:
```r
source("00_run_all.R")
```

---

## 📂 What Gets Created

### Data Files (01_data_derived/)
- `cleaned_data.rds` - Main dataset
- `regression_models.rds` - All statistical models
- `results_summary.csv` - Key findings
- Plus 16 more analysis files

### Report & Figures (03_report/)
- `Final_Report.html` - **Main report (open this!)**
- `figure_dropout_by_gender.png`
- `figure_treatment_effects.png`
- `figure_heterogeneity_gender.png`
- `figure_secondary_outcomes.png`
- `figure_sample_sizes.png`

**Total:** 24 files generated automatically

---

## ⚡ Super Quick Reference

```r
# FIRST TIME SETUP
source("00_install_packages.R")

# RUN ANALYSIS  
source("00_run_all.R")

# VIEW REPORT
browseURL("03_report/Final_Report.html")

# START FRESH (optional)
source("00_reset_and_cleanup.R")
```

---

## ❓ Common Questions

**Q: Do I need to set the working directory?**  
A: No! The scripts auto-detect the correct directory.

**Q: What if I get an error about missing packages?**  
A: Run `source("00_install_packages.R")` again.

**Q: Can I run individual steps?**  
A: Yes! Run scripts in `02_code/` folder in order (01, 02, 03, 04).

**Q: Where is the final report?**  
A: `03_report/Final_Report.html` - Open in any web browser.

**Q: Does this modify my raw data?**  
A: No! Raw data is never modified. All outputs go to separate folders.

**Q: Can I run this on Windows/Mac/Linux?**  
A: Yes! Works on all platforms. Paths are automatically adjusted.

---

## 🎯 What the Analysis Does

1. **Data Processing** (Script 01)
   - Loads 4 CSV files from Raw data/
   - Merges student and school data
   - Handles missing values
   - Creates analysis variables

2. **Descriptive Analysis** (Script 02)
   - Balance checks (treatment vs control)
   - Attrition analysis
   - Summary statistics

3. **Econometric Analysis** (Script 03)
   - Primary regressions (school dropout)
   - Heterogeneity by gender
   - Secondary outcomes (pregnancy, marriage)
   - All with clustered standard errors

4. **Visualizations** (Script 04)
   - 5 publication-quality figures
   - Treatment effects plots
   - Gender heterogeneity charts

5. **Report Generation**
   - Professional HTML report
   - Executive summary
   - Methodology section
   - Results with tables and figures
   - Policy recommendations

---

## 💡 Pro Tips

**Tip 1:** Always run from the `pre_doc` directory

**Tip 2:** If unsure, just run: `source("00_run_all.R")`

**Tip 3:** Check console for progress messages

**Tip 4:** HTML report works without LaTeX (PDF requires LaTeX)

**Tip 5:** See `README.md` for detailed project information

---

## 🆘 Troubleshooting

**Error: "Cannot find project directories"**
```r
# Solution: Set working directory
setwd("/path/to/pre_doc")  # Adjust path
source("00_run_all.R")
```

**Error: "There is no package called 'fixest'"**
```r
# Solution: Install packages
source("00_install_packages.R")
```

**PDF generation fails**
- Don't worry! HTML report has identical content
- HTML works on all systems without additional software

**Analysis runs but no report**
- Check: `03_report/` folder
- Report file: `Final_Report.html`
- Right-click → Open with → Browser

---

## 📊 Example Complete Workflow

```r
# 1. Open RStudio, navigate to pre_doc folder

# 2. Install packages (one time)
source("00_install_packages.R")
# Wait for: "SUCCESS! All packages installed..."

# 3. Run analysis
source("00_run_all.R")
# Wait 5-10 minutes, watch progress messages

# 4. Open report
browseURL("03_report/Final_Report.html")

# DONE! Report opens in your web browser
```

---

## 📈 Expected Results

**Data:** 9,690 students across 165 schools

**Key Findings:**
- Dropout reduced by ~3-5 percentage points
- Effects stronger for female students
- Teen pregnancy reduced by ~4.6 pp
- Early marriage reduced by ~2.1 pp

**Statistical Significance:** Most effects p < 0.05

---

## 🔍 Checking Everything Worked

After running, verify these files exist:

```bash
# Check data files
ls 01_data_derived/cleaned_data.rds          # Should exist
ls 01_data_derived/regression_models.rds     # Should exist

# Check report
ls 03_report/Final_Report.html               # Should exist

# Check figures
ls 03_report/figure_*.png                    # Should show 5 files
```

If all exist: **Success!** ✅

---

## 📝 Summary

**To run the complete analysis:**

1. `source("00_install_packages.R")` ← First time only
2. `source("00_run_all.R")` ← Every time
3. Open `03_report/Final_Report.html` ← View results

**That's all you need to know!**

---

**Need more help?** See `README.md` for comprehensive documentation.

**Last Updated:** December 17, 2025
