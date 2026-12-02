(map! "C-="   #'doom/increase-font-size
      "C--"   #'doom/decrease-font-size
      "C-0"   #'doom/reset-font-size)

(map! :leader
      (:prefix "t"
       :desc "Spacious padding"    "P" #'spacious-padding-mode)
      (:prefix "n"
       :desc "Open inbox"          "i" (cmd! (find-file (expand-file-name "inbox.org" org-directory)))))
