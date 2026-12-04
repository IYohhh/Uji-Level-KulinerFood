
import { put } from '@vercel/blob';

export const uploadImage = async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        message: 'File gambar belum dipilih'
      });
    }

    const blob = await put(
      `produk/${Date.now()}-${req.file.originalname}`,
      req.file.buffer,
      {
        access: 'public',
        contentType: req.file.mimetype,
      }
    );

    res.status(200).json({
      message: 'Foto berhasil diupload',
      url: blob.url,
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      message: 'Gagal mengupload foto'
    });
  }
};
