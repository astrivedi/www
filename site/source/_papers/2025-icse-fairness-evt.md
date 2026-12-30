---
{
  "layout": "paper",
  "title": "Fairness Testing through Extreme Value Theory",
  "authors": [
    "Verya Monjezi",
    "Ashutosh Trivedi",
    "Vladik Kreinovich",
    "Saeid Tizpaz-Niari"
  ],
  "venue": "ICSE '25: Proceedings of the IEEE/ACM 47th International Conference on Software Engineering ",
  "year": 2025,
  "date": "10 September 2025",
  "tags": [
    "accountableSE"
  ],
  "selected": true,
  "pdf": "/assets/papers/2025-icse-fairness-evt.pdf",
  "bibtex": "/assets/papers/2025-icse-fairness-evt.bib",
  "abstract": "Data-driven software is increasingly being used as a critical component of automated decision-support systems. Since this class of software learns its logic from historical data, it can encode or amplify discriminatory practices. Previous research on algorithmic fairness has focused on improving average-case fairness. On the other hand, fairness at the extreme ends of the spectrum, which often signifies lasting and impactful shifts in societal attitudes, has received significantly less emphasis. Leveraging the statistics of extreme value theory (EVT), we propose a novel fairness criterion called extreme counterfactual discrimination (ECD). This criterion estimates the worst-case amounts of disadvantage in outcomes for individuals solely based on their memberships in a protected group. Utilizing tools from search-based software engineering and generative AI, we present a randomized algorithm that samples a statistically significant set of points from the tail of ML outcome distributions even if the input dataset lacks a sufficient number of relevant samples. We conducted several experiments on four ML models (deep neural networks, logistic regression, and random forests) over 10 socially relevant tasks from the literature on algorithmic fairness. First, we evaluate the generative AI methods and find that they generate sufficient samples to infer valid EVT distribution in 95% of cases. Remarkably, we found that the prevalent bias mitigators reduce the average-case discrimination but increase the worst-case discrimination significantly in 5% of cases. We also observed that even the tail-aware mitigation algorithm -- MiniMax-Fairness -- increased the worst-case discrimination in 30% of cases. We propose a novel ECD-based mitigator that improves fairness in the tail in 90% of cases with no degradation of the average-case discrimination.",
  "arxiv": "https://arxiv.org/abs/2501.11597",
  "abstract_source": "https://arxiv.org/abs/2501.11597",
  "research_question": "When averages hide discrimination",
  "plain_summary": "In some of our experiments, a bias mitigation method reduced discrimination on average while making the worst case significantly worse. We use extreme value theory to estimate how large that disadvantage can be, even when severe cases are rare."
}
---
