"The v2-wash preset: one generation of type 0's v2 prompt, sent verbatim, and its item parser. The preset closes when that generation ends; the multi-pass washing machine is shelved (dc-fix6-c)."

(import os
        re
        taskdagger.wash :as wash)

(setv PROMPT-REL "v2-wash.md"
      ITEM-RX (re.compile r"^\s*(?:-\s+)?(?:(\d+)\.?\s+)?(?:([ABC]):\s*)?(.*?)\s*$"))

(defn prompt-path []
  "The prompt shipped beside this module (a view of t-wash-v2-prompt, dc-fix6-b), so an installed wheel has it."
  (os.path.join (os.path.dirname (os.path.abspath __file__)) PROMPT-REL))

(defn item-of [line]
  "(tag, text) of one reply LINE, or None: the slot letter when present, else the item's own number."
  (setv m (re.match ITEM-RX line))
  (when (and m (or (.group m 1) (.group m 2)) (.group m 3))
    #((or (.group m 2) (.group m 1)) (.group m 3))))

(defn parse-items [text]
  "(items as (tag, text), escalate) from numbered lines (as the v2 prompt asks) and lines slotted A:, B: or C:; a C item naming systemic escalates."
  (when (not (isinstance text str))
    (raise (TypeError f"text must be str, got {(. (type text) __name__)}")))
  (setv items (lfor line (.splitlines text) :setv it (item-of line) :if it it))
  #(items (any (gfor [tag t] items (and (= tag "C") (in "systemic" t))))))

(defn read-prompt []
  (with [f (open (prompt-path) :encoding "utf-8")] (.read f)))

(defn v2-closed [passes]
  "True once one pass is recorded: the preset is one generation of the prompt, closed when that generation ends."
  (when (any (gfor p passes (< p.new-items 0)))
    (raise (ValueError "a pass cannot surface a negative number of items")))
  (>= (len passes) 1))

(defn pass-prompt [record]
  "The v2 prompt exactly as written; the record keeps the scope."
  (read-prompt))

(defn run [record call-model [options None]]
  "The one v2 generation: send the prompt, keep only items not already recorded, close."
  (setv [text tokens] (wash.reply-parts (call-model (pass-prompt record)))
        [pairs escalate] (parse-items text)
        seen (sfor i record.items i.text) fresh [])
  (for [[tag t] pairs :if (not-in t seen)]
    (.add seen t)
    (.append fresh #(tag t)))
  (setv new (wash.append-pass record fresh escalate tokens))
  #(new (v2-closed new.passes)))
