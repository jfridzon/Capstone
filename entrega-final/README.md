# ModelMatch: final submission

IDS 3000 Business Intelligence Capstone · Prof. Avi Giloni · Yeshiva University
Team: Jaime Fridzon, Nessim Betesh, Mark Benzaquen, Marco Fnounou, Eli Wulfsohn
Presentation: Monday, December 28, 2026, 9:30 AM (Zoom)

| File | What it is |
|---|---|
| `ModelMatch_pitch.pptx` | The presentation: 12 pitch slides + 2 appendix slides (13–14) with technical questions |
| `ModelMatch_pitch.pdf` | The same presentation as a PDF |
| `ModelMatch_white_paper.html` | White paper: business problem, data, transformations, models, results, how to replicate and adapt. Opens without internet |
| `ModelMatch_white_paper.pdf` | The same white paper as a PDF |
| `ModelMatch_appendix.pdf` | The 5 appendix questions as a separate 2-page PDF (two of them appear on slides 13–14 of the pitch) |
| `ModelMatch_code.zip` | All R code (`code/`, steps 00–10) with its results in `code/output/`. See "How to run the code" below |

**Live app:** https://jfridzon.github.io/Capstone/
**Full project (code, data source, history):** https://github.com/jfridzon/Capstone

## How to run the code

The zip holds the `code/` folder. The scripts also read the vote data (`data/`), the 2026 files (`data/2026/`) and the app files (`app/`), which are in the public repository. So:

1. Download or clone https://github.com/jfridzon/Capstone and open the folder in R or RStudio.
2. Install the packages once: `install.packages(c("pROC", "glmnet", "jsonlite"))`.
3. From the repository root, run `Rscript code/00_run_all.R` (about 2 minutes). It ends in `ALL CHECKS PASSED`.

The zip is the same `code/` folder that is in the repository, so you can also unzip it over the repository's `code/` folder.

**Data.** The vote data (`data/lmarena_votes.csv`, 33 MB) is not attached. It is in the public repository, and its source (LMArena *arena-human-preference-140k*, CC-BY-4.0, Hugging Face) is documented in `data/README.md`.

*Prepared with assistance from Claude (Anthropic) and ChatGPT (OpenAI).*
