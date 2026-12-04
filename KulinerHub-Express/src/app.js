
require("dotenv").config();

const express = require("express");
const cors = require("cors");
const path = require("path");
const multer = require("multer");

const app = express();

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Penyimpanan file lokal hanya untuk development
if (process.env.NODE_ENV !== "production") {
  app.use("/uploads", express.static(path.join(__dirname, "uploads")));
}

// Konfigurasi upload gambar
const upload = multer({
  storage: multer.memoryStorage(),
  limits: {
    fileSize: 5 * 1024 * 1024, // Maksimal 5 MB
  },
  fileFilter: (req, file, cb) => {
    const allowedTypes = [
      "image/jpeg",
      "image/png",
      "image/webp",
    ];

    if (!allowedTypes.includes(file.mimetype)) {
      return cb(new Error("Format gambar harus JPG, PNG, atau WEBP."));
    }

    cb(null, true);
  },
});

// Halaman utama
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "Selamat datang di KulinerHub API!",
    version: "1.0.0",
    endpoints: {
      health: "/api/health",
      auth: "/api/auth",
      users: "/api/users",
      categories: "/api/categories",
      stores: "/api/stores",
      products: "/api/products",
      orders: "/api/orders",
      upload: "/api/upload/image",
    },
  });
});

// Health check
app.get("/api/health", async (req, res) => {
  try {
    const db = require("./config/database");
    await db.query("SELECT 1");

    res.json({
      success: true,
      message: "API dan database berjalan.",
      data: { status: "ok" },
    });
  } catch (err) {
    console.error("Health check gagal:", err.message);

    res.status(503).json({
      success: false,
      message: "Database tidak tersedia.",
      data: { status: "unavailable" },
    });
  }
});

// Upload gambar ke Vercel Blob
app.post("/api/upload/image", upload.single("image"), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: "Pilih gambar terlebih dahulu.",
      });
    }

    // Dynamic import agar kompatibel dengan CommonJS
    const { put } = await import("@vercel/blob");

    const extension = {
      "image/jpeg": "jpg",
      "image/png": "png",
      "image/webp": "webp",
    }[req.file.mimetype];

    const filename = `produk/${Date.now()}-${Math.round(
      Math.random() * 1000000
    )}.${extension}`;

    const blob = await put(filename, req.file.buffer, {
      access: "public",
      contentType: req.file.mimetype,
    });

    return res.status(200).json({
      success: true,
      message: "Foto berhasil diupload.",
      data: {
        url: blob.url,
        filename: blob.pathname,
      },
    });
  } catch (err) {
    console.error("Upload gambar gagal:", err);

    return res.status(500).json({
      success: false,
      message: "Gagal mengupload foto.",
      error: err.message,
    });
  }
});

// Routes
app.use("/api/auth", require("./routes/authRoutes"));
app.use("/api/users", require("./routes/userRoutes"));
app.use("/api/categories", require("./routes/categoryRoutes"));
app.use("/api/stores", require("./routes/storeRoutes"));
app.use("/api/products", require("./routes/productRoutes"));
app.use("/api/orders", require("./routes/orderRoutes"));

// Route tidak ditemukan
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: "Endpoint tidak ditemukan.",
  });
});

// Error handler
app.use((err, req, res, next) => {
  console.error(err);

  res.status(400).json({
    success: false,
    message: err.message || "Terjadi kesalahan.",
  });
});

// Export untuk Vercel
module.exports = app;
  