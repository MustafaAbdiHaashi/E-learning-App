const express = require('express');
const router = express.Router();
const { protect } = require('../middleware/authMiddleware');
const {
    sendMessage,
    getMessages,
    getConversations
} = require('../controllers/messageController');

router.post('/', protect, sendMessage);
router.get('/:courseId/:otherUserId', protect, getMessages);
router.get('/conversations', protect, getConversations);

module.exports = router;
