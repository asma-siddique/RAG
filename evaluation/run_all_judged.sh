#!/bin/sh
# Generation phase of the judged evaluation (answers are saved to results/<config>/responses.json;
# judge_pending.py scores them in parallel on the judge model's separate quota).
# Paced for the Groq free tier (8K tokens/min on the generator). Configs whose answers already
# exist are skipped, so the script can be re-run after an interruption.
set -u
cd /work/evaluation
run() {  # $1 = experiment prefix, $2 = result folder, rest = extra args
  if [ -f "results/$2/responses.json" ]; then echo "skip $2 (answers saved)"; return; fi
  prefix=$1; shift; shift
  python -u experiments.py --only "$prefix" --no-judge --workers 1 --pace 25 "$@"
}
run B B_baseline
run I I_hybrid_judged  --suffix _judged --ids @subset_experiments.txt
run C C_c1024_judged   --suffix _judged --ids @subset_experiments.txt
run G G_k10_judged     --suffix _judged --ids @subset_experiments.txt
run H H_rerank_judged  --suffix _judged --ids @subset_experiments.txt
echo "generation phase done"
