(import taskdagger.diag :as diag
        taskdagger.nodes [Pos])

(setv NOARG (object))

(defn of-severities [severities]
  (lfor s severities (diag.Diagnostic :code "X000" :severity s :message "m")))

(defn has-errors-of [[severities None] [raw NOARG]]
  (diag.has-errors (if (is raw NOARG) (of-severities severities) raw)))

(defn summary-of [[severities None] [raw NOARG]]
  (diag.summary (if (is raw NOARG) (of-severities severities) raw)))

(defn format-of [code severity message [origin None] [line None] [col None] [hint None] [subject None]]
  "format-text of a Diagnostic; a Pos is built whenever LINE is given."
  (setv pos (if (is line None) None (Pos origin line col)))
  (diag.format-text (diag.Diagnostic :code code :severity severity :message message :pos pos :hint hint :subject subject)))

(defn plist-of [[code None] [severity None] [message None] [raw NOARG]]
  (diag.to-plist (if (is raw NOARG)
                     (diag.Diagnostic :code code :severity severity :message message)
                     raw)))

(defn sorted-codes [[specs None] [raw NOARG]]
  "Codes of sort-diags over SPECS of (code origin line col); origin nil means no pos."
  (if (is-not raw NOARG)
      (diag.sort-diags raw)
      (lfor d (diag.sort-diags
                (lfor [code origin line col] specs
                       (diag.Diagnostic :code code :severity "info" :message "m"
                                       :pos (if (is origin None) None (Pos origin line col)))))
            d.code)))
