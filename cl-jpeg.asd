(asdf:defsystem :cl-jpeg
  :name "cl-jpeg"
  :version "2.8"
  :license "BSD"
  :description "A self-contained baseline JPEG codec implementation"
  :author "Eugene Zaikonnikov; contributions by Kenan Bölükbaşı, Manuel Giraud, Cyrus Harmon and William Halliburton"
  :components ((:file "package")
	       (:file "jpeg" :depends-on ("package"))
               (:file "io" :depends-on ("jpeg")))
  :in-order-to ((asdf:test-op (asdf:test-op "cl-jpeg/tests"))))

(asdf:defsystem "cl-jpeg/tests"
  :depends-on ("cl-jpeg")
  :components ((:module "tests"
                :components ((:static-file "odd-420-baseline.jpg")
                             (:static-file "odd-420-progressive.jpg")
                             (:file "codec")
                             (:file "progressive"))))
  :perform (asdf:test-op (operation system)
             (declare (ignore operation system))
             (uiop:symbol-call '#:jpeg '#:test-grayscale-encoding)
             (uiop:symbol-call '#:jpeg '#:test-descriptor-reuse)
             (uiop:symbol-call '#:jpeg '#:test-frame-dimensions)
             (uiop:symbol-call '#:jpeg '#:test-grayscale-bmp)
             (uiop:symbol-call '#:jpeg '#:test-progressive-decode)))
