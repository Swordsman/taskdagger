# Questions for type 0 after redo 3b (dc-redo-final)

Each question survived rule 2 (fit with the design, ruling out readings that make no sense). Candidate readings are listed; nothing below was acted on beyond the default named.

1. Procedure-first execution (TypeSafe chat e04ddf5f t31, oq-procedure-first). "everything ... which can possibly be modeled as procedural code being modeled as procedural code, with jev being used for inference style decisions at precisely defined junctions."
   a. A taskdagger rule: the executor and workers prefer code, then Jev at named junctions, then full inference.
   b. A delegation rule for all of type 0's work, living in memory, not in taskdagger.
   c. Both. Default: recorded as a maybe, nothing built.

2. Plugin-copy mechanism (oq-plugin-mirror). The policy is settled (one source, plugin copy is a generated reflection, never hand-edited: dc-plugin-copy). The mechanism is not, because 2026-10-21 suggests "github automation" and 2026-09 says "we have absolutely no CI here, at all".
   a. A GitHub automation in the plugin repo pulls and reflects on push.
   b. A `taskdagger package` plus reflect-plugin run at release, by hand or by the agent.
   c. The "no CI" remark was about that dev repo only, so (a) is fine for the plugin repo. Default: (b) is what is specified; (a) can call the same command.

3. llms.txt or llms.md (dc-doc-audience). Type 0 wrote "llms.txt" (2026-08-02); the brief said "llms.md". Built as skill/llms.txt, an agent index beside SKILL.md, per type 0's wording.
   a. Keep llms.txt as an index of the agent docs.
   b. llms.txt should replace SKILL.md as the agent entry point (unlikely: the skill format requires SKILL.md).
   c. The skill bundle also needs its own human README (today README.md is the package-root doc). Default: (a), no bundle README.

4. Reader choice after full Hy source (dc-reader-choice, revised). Source is ordinary Hy by default. The user's choice survives as the root's `:reader canonical`, which keeps source inside the canonical grammar so the in-house reader can read it.
   a. Keep the choice as specified.
   b. Drop the choice: Hy always reads source, the in-house reader only checks canonical output.
   Default: (a), because type 0 leaned toward an end-user choice (t44.1) and nothing rules it out. The token-cost comparison now compares Hy source with canonical text.

5. when/when-not and where/where-not forms (oq-when-where, t28, type 0 asked "or is that ... yagni?"). Default: maybe, decided when a real suite needs one.

6. Spec linter t44 points 17 and 18 are still unread (the chat tool cuts after point 16). Please paste them.

7. Operator notes off-source (dc-doc-audience). Type 0 ruled the data-hazard notes "don't keep it with the source", which is the one deliberate exception to everything deriving from the tree. Where should they live: a GitHub Pages page of the dev repo (type 0's 2026-08-02 idea), or somewhere else? Default: not written by this redo.
