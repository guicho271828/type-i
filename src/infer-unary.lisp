(in-package :type-i)

;;; unary function

(define-inference-rule unary-function (test)
  (match test
    ;; Only matches (to do symbol manipulation) when the function is
    ;; actually specified as a symbol; This preserves compatibility
    ;; for lambda expressions
    ((list (and (type symbol) function) '?)
     (let ((name (symbol-name function)))
       (match (subseq name (- (length name) 2) (length name))
	 ;; When ending with -p infer type to be named all but last 2 characters
	 ;; e.g. pred `foo-bar-p' -> type `foo-bar' 
         ((string #\- #\P)
          (when-let ((typesym (find-symbol (subseq name 0 (- (length name) 2))
                                           (symbol-package function))))
            (typep-form typesym)))
	 ;; When ending with p or ? infer type to be all but last character
	 ;; e.g. pred `stringp' -> type string and pred `foo-bar?' -> type `foo-bar'
         ((or (string _ #\P) (string _ #\?))
          (when-let ((typesym (find-symbol (subseq name 0 (- (length name) 1))
                                           (symbol-package function))))
            (typep-form typesym))))))))

(defun typep-form (typesym)
  (when-let ((compounds (all-compound-types typesym)))
    ;; array, (array), (array *), ...
    (mapcar (lambda (x) `(typep ? ',x)) compounds)))

