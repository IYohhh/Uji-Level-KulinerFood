const path = require('path');
const { randomUUID } = require('crypto');
const { put } = require('@vercel/blob');

class ProductImageStorageError extends Error {
  constructor(message, options) {
    super(message, options);
    this.name = 'ProductImageStorageError';
  }
}

const saveProductImage = async (file) => {
  if (process.env.VERCEL === '1') {
    if (!process.env.BLOB_READ_WRITE_TOKEN) {
      throw new ProductImageStorageError(
        'Penyimpanan foto belum siap. Hubungkan Blob Store ke project Vercel.'
      );
    }

    if (!file.buffer) {
      throw new ProductImageStorageError(
        'Data foto produk tidak tersedia untuk diunggah.'
      );
    }

    const extension = path.extname(file.originalname).toLowerCase();
    try {
      const blob = await put(
        `products/${randomUUID()}${extension}`,
        file.buffer,
        {
          access: 'public',
          contentType: file.mimetype
        }
      );
      return blob.url;
    } catch (err) {
      throw new ProductImageStorageError(
        'Foto gagal disimpan. Periksa konfigurasi Vercel Blob.',
        { cause: err }
      );
    }
  }

  if (!file.filename) {
    throw new ProductImageStorageError(
      'File foto produk tidak tersimpan di server.'
    );
  }

  return `/uploads/products/${file.filename}`;
};

module.exports = { saveProductImage, ProductImageStorageError };
