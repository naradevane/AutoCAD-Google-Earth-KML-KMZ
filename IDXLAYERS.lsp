(defun c:IDXLAYERS ( / fname f lay count )
  ;; Minta user pilih lokasi & nama file output
  (setq fname (getfiled "Simpan Daftar Layer (CSV/TXT)" "" "csv;txt" 1))
  (if fname
    (progn
      ;; Buka file untuk ditulis
      (setq f (open fname "w"))
      ;; Tulis header
      (write-line "No,Nama Layer" f)
      ;; Ambil layer pertama
      (setq lay (tblnext "LAYER" T))
      (setq count 1)
      ;; Loop semua layer
      (while lay
        (write-line
          (strcat (itoa count) "," (cdr (assoc 2 lay)))
          f
        )
        (setq lay (tblnext "LAYER"))
        (setq count (1+ count))
      )
      (close f)
      (princ
        (strcat "\n✅ Berhasil! "
                (itoa (1- count))
                " layer tersimpan di: "
                fname
        )
      )
    )
    (princ "\n❌ Dibatalkan.")
  )
  (princ) ; silent exit
)