const express = require('express');
const multer = require('multer');
const path = require('path');
const router = express.Router();

// Set storage engine
const storage = multer.diskStorage({
    destination(req, file, cb) {
        cb(null, 'uploads/videos/');
    },
    filename(req, file, cb) {
        cb(null, `${file.fieldname}-${Date.now()}${path.extname(file.originalname)}`);
    }
});

function checkFileType(file, cb) {
    const filetypes = /mp4|mov|avi|wmv|mkv/;
    const extname = filetypes.test(path.extname(file.originalname).toLowerCase());
    // On some platforms, mimetype might be generic, so we prioritize extension
    const mimetype = filetypes.test(file.mimetype) || file.mimetype === 'application/octet-stream';

    if (extname && (mimetype || !file.mimetype)) {
        return cb(null, true);
    } else {
        cb('Error: Videos Only!');
    }
}

const upload = multer({
    storage,
    fileFilter: function (req, file, cb) {
        checkFileType(file, cb);
    }
});

router.post('/video', upload.single('video'), (req, res) => {
    if (!req.file) {
        return res.status(400).json({ message: 'Please upload a video file' });
    }
    res.status(200).json({
        message: 'Video uploaded successfully',
        url: `/uploads/videos/${req.file.filename}`
    });
});

module.exports = router;
