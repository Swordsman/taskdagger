"Presets shipped as selectable defaults for the wash slot. Each preset keeps its own stop rule in its own code."

(import dataclasses [dataclass]
        typing [Callable]
        os
        re
        taskdagger.diag [Diagnostic]
        taskdagger.wash [WashError]
        taskdagger.wash_presets.v2_wash :as v2)

(setv PRESETS ["v2-wash" "none"])

(defclass [(dataclass :frozen True)] Preset []
  #^ str name
  #^ object prompt-path
  #^ Callable run
  #^ object parse)

(defn run-none [record call-model options]
  "The no-wash preset: sends nothing and closes with zero passes."
  #(record True))

(defn load-preset [name]
  "The Preset NAME; WashError Y007 for an unknown name."
  (cond (= name "v2-wash") (Preset "v2-wash" (v2.prompt-path) v2.run v2.parse-items)
        (= name "none") (Preset "none" None run-none None)
        True (raise (WashError "Y007" f"unknown wash preset {name !r}; expected one of {PRESETS}"))))

(setv STOP-WORDS (re.compile r"\b(empty|dry|threshold|consecutive|closure)\b|\b\d+\s+pass(es)?\b|\b(one|two|three|four|five|six|seven|eight|nine|ten)\s+pass(es)?\b" re.I))

(defn preset-text [preset]
  (if (is preset.prompt-path None)
      ""
      (with [f (open preset.prompt-path :encoding "utf-8")] (.read f))))

(defn check-text [text]
  "Y008 when prompt TEXT names a stop rule; the word stop alone is not a finding."
  (if (re.search STOP-WORDS text)
      [(Diagnostic "Y008" "error" "wash prompt names a stop rule; keep it in preset code" :subject "prompt")]
      []))

(defn check-preset [preset]
  "Diagnostics for PRESET's prompt text."
  (when (not (isinstance preset Preset))
    (raise (TypeError f"preset must be a Preset, got {(. (type preset) __name__)}")))
  (check-text (preset-text preset)))
