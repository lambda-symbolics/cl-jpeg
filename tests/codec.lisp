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
        (flet ((encode (entry factor)
                 (let ((table (map 'vector (lambda (row) (fill (copy-seq row) entry))
                                   +q-luminance+)))
                   (encode-image file pixels 1 8 8 :q-tabs (vector table) :q-factor factor)
                   (with-open-file (in file :element-type 'uint8)
                     (loop for byte = (read-byte in nil) while byte collect byte)))))
          ;; Compare with explicit tables at the identity factor, including ties and the minimum.
          (loop for (factor expected) in '((32 6) (48 8) (63 11) (1 1)) do
            (assert (equal (encode 11 factor) (encode expected 64)))))
        (loop for quality from 1 to 5 do
          (encoding-wrapper file pixels 1 8 8 :quality quality)
          (check-image)))))
  (assert (handler-case
              (progn
                (encode-image-stream (make-broadcast-stream) (allocate-buffer 8 8 3) 3 8 8
                                     :q-tabs (vector +q-luminance+))
                nil)
            (invalid-quantization-tables () t))))

(defun test-descriptor-reuse ()
  "Read successive streams through a descriptor, alternating input modes."
  (let ((image (make-descriptor)))
    (flet ((check-file (name cached)
             (let* ((file (asdf:system-relative-pathname "cl-jpeg/tests" name))
                    (expected (multiple-value-list (decode-image file))))
               (with-open-file (in file :element-type 'uint8)
                 (assert (equalp expected (multiple-value-list
                                           (decode-stream in :descriptor image :cached-source-p cached)))))
               (when cached
                 (assert (equalp expected (multiple-value-list
                                           (decode-stream nil :descriptor image :cached-source-p t))))))))
      (check-file "tests/odd-420-baseline.jpg" nil)
      (check-file "tests/odd-420-progressive.jpg" t)
      (check-file "tests/odd-420-baseline.jpg" nil))))

(defun test-frame-dimensions ()
  "Probe both frame kinds without creating a raster."
  (dolist (name '("tests/odd-420-baseline.jpg" "tests/odd-420-progressive.jpg"))
    (let ((file (asdf:system-relative-pathname "cl-jpeg/tests" name))
          (image (make-descriptor)))
      (assert (equal (multiple-value-list (jpeg-file-dimensions file)) '(19 23 3 nil)))
      (with-open-file (in file :element-type 'uint8)
        (assert (equal (multiple-value-list (decode-stream-height-width-ncomp in :descriptor image))
                       '(19 23 3 nil)))
        (assert (plusp (file-position in)))
        (assert (null (descriptor-buffer image)))))))

(defun test-grayscale-bmp ()
  "Compare padded, bottom-up BMP rows with an asymmetric decoded image."
  (uiop:with-temporary-file (:pathname jpeg :type "jpg")
    :close-stream
    (uiop:with-temporary-file (:pathname bmp :type "bmp")
      :close-stream
      (let ((pixels (allocate-buffer 2 3 1)))
        (replace pixels #(20 80 220 70 150 180))
        (encode-image jpeg pixels 1 2 3))
      (delete-file bmp)
      (jpeg-to-bmp :infile jpeg :outfile bmp)
      (let ((decoded (decode-image jpeg)))
        (with-open-file (in bmp :element-type 'uint8)
          (file-position in 54)
          (loop for y downfrom 1 to 0 do
            (dotimes (x 3)
              (loop repeat 3 do (assert (= (read-byte in) (aref decoded (+ (* y 3) x))))))
            (loop repeat 3 do (assert (zerop (read-byte in)))))
          (assert (null (read-byte in nil))))))))