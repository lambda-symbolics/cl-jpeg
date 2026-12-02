(in-package #:jpeg)

(defun test-progressive-decode ()
  "Test that an odd-sized progressive JPEG with restart markers decodes like the baseline JPEG."
  ;; Both files contain the same coefficients. The progressive file was written
  ;; by jpegtran -copy none -restart 2B -progressive.
  (let* ((baseline (asdf:system-relative-pathname "cl-jpeg/tests" "tests/odd-420-baseline.jpg"))
         (progressive (asdf:system-relative-pathname "cl-jpeg/tests" "tests/odd-420-progressive.jpg")))
    (assert (equalp (multiple-value-list (decode-image baseline))
                    (multiple-value-list (decode-image progressive))))))