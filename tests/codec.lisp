(in-package #:jpeg)

(defun test-grayscale-encoding ()
  "Round-trip a uniform grayscale image with the default tables and all quality presets."
  (uiop:with-temporary-file (:pathname file :type "jpg")
    :close-stream
    (let ((pixels (fill (allocate-buffer 8 8 1) 64)))
      (flet ((check-image ()
               (multiple-value-bind (decoded height width components) (decode-image file)
                 (assert (equal (list height width components) '(8 8 1)))
                 (assert (every (lambda (value) (<= 63 value 65)) decoded)))))
        (encode-image file pixels 1 8 8)
        (check-image)
        (loop for quality from 1 to 5 do
          (encoding-wrapper file pixels 1 8 8 :quality quality)
          (check-image)))))
  (assert (handler-case
              (progn
                (encode-image-stream (make-broadcast-stream) (allocate-buffer 8 8 3) 3 8 8
                                     :q-tabs (vector +q-luminance+))
                nil)
            (invalid-quantization-tables () t))))