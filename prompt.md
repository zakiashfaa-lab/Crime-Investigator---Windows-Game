# Prompt Aset Visual — Level 3: Ruang Arsip Sejarah

## Nama karakter

- Korban: **Alya Nirmala**, 16 tahun, siswi kelas XI.
- Tersangka 1: **Pak Surya Hadi**, 54 tahun, petugas kebersihan sekolah.
- Tersangka 2: **Pak Arman Wicaksono**, 41 tahun, guru Sejarah dan pelaku.
- Tersangka 3: **Raka Mahendra**, 17 tahun, teman sekelas dan pacar Alya.

Nama berkas aset yang sudah dipasang di proyek:

- `assets/characters/alya_nirmala.png`
- `assets/characters/surya_hadi.png`
- `assets/characters/arman_wicaksono.png`
- `assets/characters/raka_mahendra.png`
- `assets/backgrounds/sekolah.png`

## Arahan gaya bersama

Gunakan arahan ini untuk semua aset agar serasi dengan karakter Crime Investigator yang sudah ada:

```text
Original semi-realistic anime graphic-novel illustration for an Indonesian detective game. Confident dark ink outlines, expressive but natural faces, textured cel-shading, restrained noir lighting, muted charcoal, slate, gray-green and warm cream palette, subtle teal rim light from the left and magenta-violet rim light from the right. Grounded modern Indonesian school setting. High readability at game UI size. No text, captions, labels, logos, signatures, watermarks, or copied existing character designs.
```

**Negative prompt untuk semua gambar:**

```text
No blood, gore, wounds, corpse, strangulation depiction, sexual violence, sexualized pose, revealing clothing, fetish styling, weapon, horror monster, exaggerated villain expression, readable text, watermark, signature, logo, extra fingers, extra limbs, duplicate people, busy background.
```

Kekerasan seksual dalam konsep hanya disebut singkat sebagai kesimpulan forensik. Jangan divisualisasikan atau diperinci. Alya selalu digambarkan hidup, berpakaian sopan, dan tidak terluka.

## Karakter

Buat setiap karakter sebagai **berkas PNG terpisah**. Format potret vertikal 2:3, badan tiga-perempat dari kepala sampai sekitar paha, posisi tegak, wajah dan tangan terlihat, menghadap sedikit ke kamera. Latar transparan, tanpa bayangan latar, tanpa teks, dan sisakan margin agar tidak terpotong saat dipakai di UI. Pertahankan pencahayaan dan ketebalan garis yang sama untuk seluruh karakter.

### Alya Nirmala — korban, siswi kelas XI

```text
Create an original character portrait of Alya Nirmala, a 16-year-old Indonesian high-school student, alive and unharmed. She has a thoughtful, kind, observant expression and carries a closed history notebook and a neat school bag. Age-appropriate Indonesian school uniform: fully buttoned white shirt, modest dark-gray skirt, simple school badge with no readable writing. Three-quarter body portrait, calm natural posture, no flirtatious pose, no makeup emphasis. Transparent background, vertical 2:3 composition. No injury, no blood, no distress scene, no corpse.
```

Potret sudah dipasang sebagai `assets/characters/alya_nirmala.png` dan hanya digunakan pada berkas korban, bukan gambar korban di TKP.

### Pak Surya Hadi — petugas kebersihan

```text
Create an original character portrait of Pak Surya Hadi, a 54-year-old Indonesian school custodian. Practical, hardworking appearance, slightly tired but approachable face, short salt-and-pepper hair. He wears a clean but well-used dark olive maintenance uniform, work trousers, an ID lanyard with a blank card, and carries a folded cleaning cloth. His expression is cautious and worried, not sinister. Three-quarter body portrait, transparent background, vertical 2:3 composition. No gloves, no evidence bag, no readable text.
```

Potret sudah dipasang sebagai `assets/characters/surya_hadi.png`.

### Pak Arman Wicaksono — guru Sejarah

```text
Create an original character portrait of Pak Arman Wicaksono, a 41-year-old Indonesian history teacher. Neat, composed professional appearance, short dark hair, modest light-gray teacher shirt, dark trousers, staff ID with a blank card, and a thin folder containing plain papers. Add only a faint blue-chalk smudge on a couple of fingertips as a subtle clue; do not make it conspicuous. His expression is controlled and thoughtful, not a caricature or obvious villain. Three-quarter body portrait, transparent background, vertical 2:3 composition. No weapons, no readable text.
```

Potret sudah dipasang sebagai `assets/characters/arman_wicaksono.png`.

### Raka Mahendra — teman sekelas

```text
Create an original character portrait of Raka Mahendra, a 17-year-old Indonesian high-school student. He wears a modest, fully buttoned white school shirt, dark-gray school trousers, and a plain school backpack strap. His expression is defensive and uneasy, with a tense brow, but he is not physically aggressive. Age-appropriate appearance and posture. Three-quarter body portrait, transparent background, vertical 2:3 composition. No weapons, no threatening gesture, no readable school badge or text.
```

Potret sudah dipasang sebagai `assets/characters/raka_mahendra.png`.

## Latar TKP

### Ruang Arsip Sejarah

```text
Wide 16:9 environment background for a visual-novel detective game: an old Indonesian high school history archive on the third floor, late afternoon. Tall steel and wooden archive shelves, labeled folders with no readable text, a large archive table near a window, dusty timeline maps, a corridor door and subdued institutional lighting. Leave clear negative space around important objects so evidence hitboxes can be placed separately. Show a simple white chalk outline on the floor only; no person, no corpse, no blood, no injury, no violence in progress. Original semi-realistic anime graphic-novel art, bold clean ink outlines, textured cel-shading, muted gray-green and slate palette, subtle teal and magenta rim lighting, atmospheric but not horror. No words, labels, numbers, watermark, or signature.
```

Latar yang diberikan sudah dipasang sebagai `assets/backgrounds/sekolah.png` untuk TKP dan thumbnail. Prompt ini dapat dipakai bila ingin membuat alternatif latar tanpa outline.

## Prompt barang bukti

Buat setiap item secara terpisah sebagai ilustrasi objek yang jelas dan mudah dikenali, sebaiknya PNG transparan. Gunakan gaya bersama di atas. Jangan menambahkan teks yang harus terbaca; tulisan dan label akan dibuat di dalam game.

1. **BK-01 — Tas sekolah korban**  
   ```text
   A modest school backpack placed beside an archive-room doorway, slightly open with a closed history notebook and an unopened lunch box visible. No name tag or readable text. Isolated evidence-object illustration, transparent background.
   ```
2. **BK-02 — Ponsel korban**  
   ```text
   A modern smartphone with a locked, dim screen and a generic message-notification shape, no readable letters or names. Forensic evidence-object illustration, three-quarter view, transparent background.
   ```
3. **BK-03 — Surat sobekan di loker**  
   ```text
   Two torn pieces of a small handwritten note found inside a school locker. Use only indistinct, unreadable pen strokes; do not generate legible words. No names. Isolated evidence-object illustration, transparent background.
   ```
4. **BK-04 — Kancing seragam logam**  
   ```text
   A single small silver-colored metal school-uniform button on a neutral evidence surface, with a tiny thread remnant, clean and non-graphic. Transparent background.
   ```
5. **BK-05 — Kartu akses petugas**  
   ```text
   A generic blank school staff access card near a waste bin by a stairwell. No readable name, number, barcode, or school logo. Isolated evidence-object illustration, transparent background.
   ```
6. **BK-06 — Sarung tangan karet kuning**  
   ```text
   A pair of bright yellow household cleaning gloves resting on a back archive shelf, ordinary and unremarkable, no stains. Isolated evidence-object illustration, transparent background.
   ```
7. **BK-07 — Serbuk kapur biru**  
   ```text
   A sealed forensic sample vial containing a small amount of vivid blue chalk dust beside a clean white fabric swab. No blood or biological material. Transparent background.
   ```
8. **BK-08 — Kerokan kuku / sampel DNA**  
   ```text
   A clean forensic collection kit with two sealed sample swabs and small labeled-but-blank tubes, representing trace DNA profiles. No body parts, no skin, no blood, no readable labels. Transparent background.
   ```
9. **BK-09 — Lembar remedial**  
   ```text
   A single school remedial worksheet on an archive desk, with a few blank handwritten-looking lines and a simple history timeline diagram. All writing must be illegible scribbles, no readable words or names. Transparent background.
   ```
10. **BK-10 — Buku peminjaman kunci**  
    ```text
    An open school key-checkout ledger beside one plain brass archive key. The ledger has blank ruled columns and indistinct handwriting, absolutely no readable names, dates, or numbers. Transparent background.
    ```
11. **BK-11 — CCTV gerbang samping**  
    ```text
    A monochrome CCTV still of an adult male teacher in ordinary office clothes leaving a school side gate in late afternoon, carrying a thin folder. Slight security-camera grain, wide frame, no timestamp, no readable signs, no visible student, no threatening action.
    ```
12. **BK-12 — Log kebersihan dan CCTV gedung B**  
    ```text
    A two-part police evidence-board illustration: a blank cleaning-duty schedule sheet and a grainy CCTV still showing an adult custodian working in a different school building. No readable writing, no accusation marks, no timestamps, no logos. Keep the two parts visually distinct and non-dramatic.
    ```

## Catatan produksi

- Level 3 terintegrasi sebagai kesulitan Hard: lima kesempatan salah klik, timer 30 detik per pencarian, sembilan barang bukti di TKP, tiga catatan polisi, dan tiga tersangka.
- Latar `sekolah.png` sudah memuat ilustrasi sejumlah benda bukti. Hitbox TKP dipasang mengikuti objek yang terlihat; ilustrasi barang bukti terpisah bersifat opsional.
- Jangan menulis ID BK atau deskripsi bukti ke dalam gambar.
- Untuk gambar dokumen dan layar ponsel, gunakan goresan atau bidang generik yang tidak terbaca. Teks cerita akan ditampilkan melalui UI.
- Jangan membuat ilustrasi mayat atau adegan kekerasan. TKP hanya memakai garis kapur seperti level sebelumnya.
- Level 3 terbuka setelah pelaku Level 2 ditemukan dan kasus tersebut memperoleh tiga bintang.
