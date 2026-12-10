(require "helix/editor.scm")
(require (prefix-in helix.static. "helix/static.scm"))
(require "helix/keymaps.scm")
(require "grove/grove.scm")
(require "steel-pty/term.scm")   ; :open-term, :new-term, :switch-term, :hide-terminal, :lazygit
(require "helix/components.scm")
(require "helix/themes.scm")

;; ---------------------------------------------------------------------------
;; Grove file tree (https://github.com/ivoronin/grove.hx)
;; Coloured file-type icons, tree guides, git / unsaved markers.
;; Starts hidden; Space e toggles it.
;; ---------------------------------------------------------------------------
(grove-start!
  #:visibility 'focused
  #:theme
  (grove-theme
    ;; Folder icon + name colour (local Grove patch). Use a theme key such as
    ;; "ui.text.directory" instead to follow the active Helix theme.
    #:directory-foreground (style-fg (style) (string->color "#b9bb25"))

    ;; Row highlights. The theme defaults (ui.bufferline.active = bright blue)
    ;; make git-coloured names unreadable on the current file's row.
    #:active-file-background (style-bg (style) (string->color "#37373d"))

    ;; Parent folders pinned at the top when scrolled. Default is the
    ;; ui.virtual.ruler background; an empty style uses the tree background.
    #:pinned-ancestor-row (style)
    #:cursor (style-fg (style-bg (style) (string->color "#04395e"))
                       (string->color "#ffffff"))

    ;; Git status colours (VS Code explorer style; the theme's diff.* colours are
    ;; too dark to read on highlighted rows)
    #:git-modified-foreground (style-fg (style) (string->color "#e2c08d"))
    #:git-created-foreground  (style-fg (style) (string->color "#73c991"))
    #:git-deleted-foreground  (style-fg (style) (string->color "#f48771"))
    #:git-conflict-foreground (style-fg (style) (string->color "#e4676b"))))

(define grove-open? #f)

;;@doc
;; Toggle the Grove file tree (show + focus it, or hide it)
(define (toggle-file-tree)
  (grove-visibility-toggle!)
  (set! grove-open? (not grove-open?))
  (when grove-open? (grove-focus!)))

;;@doc
;; Move to the window on the left, or into the file tree at the left edge
(define (focus-left)
  (define before (editor-focus))
  (helix.static.jump_view_left)
  (when (and grove-open? (equal? before (editor-focus)))
    (grove-focus!)))

;; ---------------------------------------------------------------------------
;; Reload buffers from disk when focus comes back to the editor: the terminal
;; regains focus (e.g. after an agent or git changed files in another pane), or
;; a popup such as lazygit closes. Only on those focus changes, never on a timer.
;; :reload throws away unsaved edits, so buffers with unsaved changes are kept:
;; with none, reload everything; otherwise reload just the current buffer if
;; it is clean.
;; ---------------------------------------------------------------------------
(require (prefix-in helix. "helix/commands.scm"))

(define (any-dirty? documents)
  (cond
    [(null? documents) #f]
    [(editor-document-dirty? (car documents)) #t]
    [else (any-dirty? (cdr documents))]))

(define (reload-clean-buffers!)
  (cond
    [(not (any-dirty? (editor-all-documents)))
     (helix.reload-all)]
    [(not (editor-document-dirty? (editor->doc-id (editor-focus))))
     (helix.reload)]))

(register-hook 'terminal-focus-gained reload-clean-buffers!)
(on-popup-close! reload-clean-buffers!)

;; ---------------------------------------------------------------------------
;; Keys
;;   Space e  -> toggle the file tree
;;               (in the tree: n -> new file, or new folder if the name ends in /)
;;   Space l g -> lazygit popup
;;   Space l r -> revert the git hunk under the cursor
;;   C-h      -> left window, or into the file tree
;;   C-l      -> right window (inside the tree: back to the editor)
;; ---------------------------------------------------------------------------
(keymap (global)
        (normal (space (e ":toggle-file-tree")
                       (l (g ":lazygit")
                          (r ":reset-diff-change")))
                (C-h ":focus-left")
                (C-l "jump_view_right")))

;; ---------------------------------------------------------------------------
;; Vue: bridge vue-language-server (v3) <-> typescript-language-server.
;; vue-language-server asks for TypeScript info with a `tsserver/request`
;; notification ([[id, command, payload]]); forward it to the tsserver running
;; @vue/typescript-plugin and send the answer back as `tsserver/response`.
;; (Same as the tsserver/request handler in the Neovim config.)
(require "helix/configuration.scm")
(require "helix/misc.scm")

(define (json-list x) (if (vector? x) (vector->list x) x))

(define (vue-forward-tsserver-request! request)
  (define fields (json-list request))
  (define id (list-ref fields 0))
  (send-lsp-command
    "typescript-language-server"
    "workspace/executeCommand"
    (hash "command" "typescript.tsserverRequest"
          "arguments" (list (list-ref fields 1) (list-ref fields 2)))
    (lambda (response)
      (send-lsp-notification
        "vue-language-server"
        "tsserver/response"
        ;; JSON object keys arrive as symbols
        (list (list id (if (and (hash? response) (hash-contains? response 'body))
                           (hash-ref response 'body)
                           void)))))))

(register-lsp-notification-handler
  "vue-language-server"
  "tsserver/request"
  (lambda (params) (for-each vue-forward-tsserver-request! (json-list params))))
