;;; shosei.el --- shosei init を対話で呼ぶ -*- lexical-binding: t -*-

;; Version: 0.1
;; URL: https://github.com/ichibeikatura/shosei
;; Package-Requires: ((emacs "29.1"))

;;; Commentary:

;; shosei 本体（同じリポジトリの Python スクリプト）のおまけ。
;; 本体が PATH の通った場所に置いてあることが前提。
;;
;; M-x shosei-init で、本のフォルダ・言語・原稿の種類・仮題・主題を順に聞いて
;; `shosei init' を走らせ、できたフォルダを dired で開く。
;; フォルダが無ければ shosei init が作る。すでにあるファイルは上書きしない。
;; 主題は1つずつ聞き、空のまま RET で終わり。

;;; Code:

(defgroup shosei nil
  "shosei（日本語の資料から本を書く作業台）を Emacs から使う。"
  :group 'tools)

(defcustom shosei-program "shosei"
  "shosei の実行ファイル。"
  :type 'string)

(defcustom shosei-default-directory "~/"
  "本のフォルダを聞くときの起点。"
  :type 'directory)

(defun shosei--read-subjects ()
  "主題を空入力まで1つずつ読み、リストで返す。"
  (let (subjects done)
    (while (not done)
      (let ((s (string-trim
                (read-string
                 (format "主題%s（空で終わり）: "
                         (if subjects
                             (concat " [" (string-join (reverse subjects) ", ") "]")
                           ""))))))
        (if (string-empty-p s)
            (setq done t)
          (push s subjects))))
    (nreverse subjects)))

(defconst shosei-kinds '("essay" "biography" "paper" "novel")
  "shosei init --kind に渡せる原稿の種類。")

;;;###autoload
(defun shosei-init (dir lang kind title subjects)
  "DIR に本のフォルダを作り（shosei init）、dired で開く.
LANG は \"ja\" か \"en\"。KIND は原稿の種類（`shosei-kinds' のどれか）。
TITLE は仮題、SUBJECTS は主題の文字列のリスト。"
  (interactive
   (let* ((dir (read-directory-name "本のフォルダ（無ければ作る）: "
                                    shosei-default-directory nil nil))
          (lang (completing-read "言語: " '("ja" "en") nil t nil nil "ja"))
          (kind (completing-read "原稿の種類: " shosei-kinds nil t nil nil "essay"))
          (title (read-string (format "仮題（既定 %s）: "
                                      (file-name-nondirectory
                                       (directory-file-name dir)))))
          (subjects (shosei--read-subjects)))
     (list dir lang kind title subjects)))
  (let* ((dir (directory-file-name (expand-file-name dir)))
         (prog (or (executable-find shosei-program)
                   (user-error "shosei が見つかりません: %s" shosei-program)))
         (args (append (list "init" dir "--lang" lang "--kind" kind)
                       (unless (string-empty-p title) (list "--title" title))
                       (when subjects (cons "--subject" subjects))))
         (buf (get-buffer-create "*shosei init*")))
    (with-current-buffer buf
      (let ((inhibit-read-only t)) (erase-buffer)))
    (if (zerop (apply #'call-process prog nil buf nil args))
        (progn
          (dired dir)
          (message "%s" (with-current-buffer buf
                          (string-trim (buffer-string)))))
      (display-buffer buf)
      (user-error "shosei init が失敗しました（*shosei init* を見てください）"))))

(provide 'shosei)
;;; shosei.el ends here
