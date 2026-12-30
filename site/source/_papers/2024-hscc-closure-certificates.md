---
{
  "layout": "paper",
  "title": "Closure Certificates",
  "authors": [
    "Vishnu Murali",
    "Ashutosh Trivedi",
    "Majid Zamani"
  ],
  "venue": "HSCC 2024",
  "year": 2024,
  "date": "2024-05-14",
  "tags": [
    "top",
    "cps",
    "theory"
  ],
  "selected": true,
  "pdf": "/assets/papers/2024-hscc-closure-certificates.pdf",
  "bibtex": "/assets/papers/2024-hscc-closure-certificates.bib",
  "slides": null,
  "video": null,
  "arxiv": "https://arxiv.org/abs/2305.17519",
  "doi": "https://doi.org/10.1145/3641513.3650120",
  "code": null,
  "abstract": "A barrier certificate, defined over the states of a dynamical system, is a real-valued function whose zero level set characterizes an inductively verifiable state invariant separating reachable states from unsafe ones. When combined with powerful decision procedures such as sum-of-squares programming (SOS) or satisfiability-modulo-theory solvers (SMT) barrier certificates enable an automated deductive verification approach to safety. The barrier certificate approach has been extended to refute omega-regular specifications by separating consecutive transitions of omega-automata in the hope of denying all accepting runs. Unsurprisingly, such tactics are bound to be conservative as refutation of recurrence properties requires reasoning about the well-foundedness of the transitive closure of the transition relation. This paper introduces the notion of closure certificates as a natural extension of barrier certificates from state invariants to transition invariants. We provide SOS and SMT based characterization for automating the search of closure certificates and demonstrate their effectiveness via a paradigmatic case study.",
  "abstract_source": "https://arxiv.org/abs/2305.17519",
  "research_question": "Proving that visits eventually stop",
  "plain_summary": "A system may return to a dangerous region several times before leaving it for good. How can we rule out infinitely many visits? A closure certificate relates states that can occur several steps apart, giving us a way to reason about repeated visits."
}
---
