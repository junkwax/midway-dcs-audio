;nyquist plug-in
;version 4
;type process
;name "DCS Prep..."
;action "Prepping for DCS..."
;author "MK2 sound tools"
;release 1.0.5
;copyright "Public domain"
;info "Cleans a clip for DCS encoding: DC/rumble removal, high-freq roll-off, anti-click fades, and an optional manual gain. For target loudness, run Effect > Normalize (-1.5 dB) after. Export as 16-bit WAV - never MP3."

;control gaindb "Boost / cut (dB, optional)" real "" 0 -24 24
;control dohp  "Remove low rumble (high-pass 90 Hz)" choice "Yes,No" 0
;control dolp  "Roll off ultrasonics (low-pass 14 kHz)" choice "Yes,No" 0
;control dofade "Anti-click edge fades (3 ms)" choice "Yes,No" 0

;; This build passes the selected audio in *track* (a single sound if the
;; clip is mono, a 2-element array if it's stereo). Use it directly - the
;; filters auto-expand across channels.
(setf ft 0.003)
(setf dur (/ len *sound-srate*))

(let* ((sig (highpass2 *track* 18.0))                  ; remove DC
       (sig (if (= dohp 0) (highpass2 sig 90.0) sig))  ; optional rumble
       (sig (if (= dolp 0) (lowpass2 sig 14000.0) sig)) ; optional ultrasonics
       (sig (if (/= gaindb 0.0)
                (scale (expt 10.0 (/ gaindb 20.0)) sig) ; optional manual gain
                sig)))
  (if (and (= dofade 0) (> dur 0.02))
      (mult sig (pwl ft 1.0 (- dur ft) 1.0 dur))       ; edge fades
      sig))
