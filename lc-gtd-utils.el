(defvar lc-gtd-directory "~/lc-gtd/"
  "Directory holding the GTD files (inbox.org, org-gtd-tasks.org, ...).")

(defvar lc-gtd-inbox-file "inbox.org"
  "Inbox file, relative to `lc-gtd-directory'.")

(defvar lc-gtd-tasks-file "org-gtd-tasks.org"
  "Tasks file, relative to `lc-gtd-directory'.")

(defvar lc-gtd-archive-file "org-gtd-archive.org"
  "Archive file for trashed items, relative to `lc-gtd-directory'.")

(defun lc-gtd--path (file)
  "Return the absolute path of FILE inside `lc-gtd-directory'."
  (expand-file-name file lc-gtd-directory))

(defun lc-gtd--inbox-count ()
  "Return the number of top-level items in the inbox file."
  (with-current-buffer (find-file-noselect (lc-gtd--path lc-gtd-inbox-file))
    (org-with-wide-buffer (how-many "^\\* " (point-min) (point-max)))))

(defun lc-gtd--is-project-p ()
  "Checks if an entry is a project"
  (save-excursion
    (while (org-up-heading-safe))
    (org-goto-first-child)))

(defun lc-gtd--subtask-p (pred)
  "Return non-nil if PRED is true for a subtask of the heading at point.
PRED is called with point on each heading below this one, at any depth."
  (let ((end (save-excursion (org-end-of-subtree t)))
	found)
    (save-excursion
      (while (and (not found) (outline-next-heading) (< (point) end))
	(setq found (funcall pred))))
    found))

(defun lc-gtd--schedule-next ()
  "If the heading at point is a subtask, offer to schedule the next one.
Moves point to that next subtask when there is one."
  (interactive)
  (when (and (> (org-current-level) 1)
	     (org-goto-sibling)
	     (org-entry-is-todo-p)
	     (y-or-n-p (format "Schedule \"%s\"? " (org-get-heading t t t t))))
    (org-schedule nil)))

(defun lc-gtd--cancel-subtasks ()
  "Mark every open subtask of the heading at point CNCL.
Org won't close a heading while it has open subtasks, so cancelling a
project starts here."
  (save-excursion
    (let ((more (org-goto-first-child)))
      (while more
	(when (org-entry-is-todo-p)
	  (org-todo "CNCL"))
	(setq more (org-goto-sibling))))))

(defun lc-gtd-schedule-today ()
  "Schedule the heading at point for today."
  (interactive)
  (org-schedule nil "+0"))

(defun lc-gtd-refile-to-file (file)
  "Refile the heading at point to the top level of FILE, then save FILE.
FILE is relative to `lc-gtd-directory'."
  (let ((path (lc-gtd--path file)))
    (org-refile nil nil (list file path nil nil))
    (when-let ((buf (find-buffer-visiting path)))
      (with-current-buffer buf (save-buffer)))))

(defun lc-gtd-insert-statistics ()
  "Inserts statitics if it's a projects"
  (when (lc-gtd--is-project-p)
    (while (org-up-heading-safe))
    (unless (string-match-p "\\[[0-9]*/[0-9]*\\]" (org-get-heading t t t t))
      (org-edit-headline (concat (org-get-heading t t t t) " [/]")))
    (org-update-statistics-cookies nil)))

(defun lc-gtd-move-to (file)
  "Refile the heading at point to FILE, then save the current buffer.
Saves both ends of the move.  FILE is relative to `lc-gtd-directory'."
  (lc-gtd-insert-statistics)
  (lc-gtd-refile-to-file file)
  (save-buffer))

(provide 'lc-gtd-utils)
