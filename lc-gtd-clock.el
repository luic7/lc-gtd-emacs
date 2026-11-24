(defvar org-clock-start-time)
(defvar org-clock-total-time)
(defvar org-clock-current-task)
(declare-function org-clock-update-mode-line "org-clock")

(defface lc-gtd-clock-task '((t (:foreground "black")))
  "Face for the clocked-in task name in the mode line."
  :group 'org-faces)

(defun lc-org-clock-string (&optional max-length)
  "Mode-line clock string: ▶ HH:MM:SS task.
MAX-LENGTH, when positive, caps the whole string's width (Org passes
`org-clock-string-limit')."
  (let* ((secs (+ (* 60 (or org-clock-total-time 0))
		  (floor (float-time (time-since org-clock-start-time)))))
	 (str (format "▶ %s (%s) "
		      (format-seconds "%.2h:%z%.2m:%.2s" secs)
		      (propertize (substring-no-properties org-clock-current-task)
				  'face 'lc-gtd-clock-task))))
    (if (and max-length (> max-length 0))
	(truncate-string-to-width str max-length nil nil "…")
      str)))

;; Use it instead of Org's default string
(advice-add 'org-clock-get-clock-string :override #'lc-org-clock-string)

;; Refresh every second while clocked in
(defvar lc-org-clock-second-timer nil
  "Timer that redraws the clock in the mode line every second.")

(defun lc-org-clock-stop-second-timer ()
  "Cancel `lc-org-clock-second-timer' if it is running."
  (when lc-org-clock-second-timer
    (cancel-timer lc-org-clock-second-timer)
    (setq lc-org-clock-second-timer nil)))

(defun lc-org-clock-start-second-timer ()
  "Start (or restart) the per-second mode-line refresh."
  (lc-org-clock-stop-second-timer)
  (setq lc-org-clock-second-timer
	(run-at-time 1 1 #'org-clock-update-mode-line)))

(add-hook 'org-clock-in-hook     #'lc-org-clock-start-second-timer)
(add-hook 'org-clock-out-hook    #'lc-org-clock-stop-second-timer)
(add-hook 'org-clock-cancel-hook #'lc-org-clock-stop-second-timer)

(provide 'lc-gtd-clock)
