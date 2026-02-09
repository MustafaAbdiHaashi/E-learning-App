const Message = require('../models/Message');
const User = require('../models/User');
const Course = require('../models/Course');

// @desc    Send a message
// @route   POST /api/messages
// @access  Private
exports.sendMessage = async (req, res) => {
    try {
        const { receiverId, courseId, content } = req.body;

        if (!receiverId || !courseId || !content) {
            return res.status(400).json({ message: 'Please provide all fields' });
        }

        const message = await Message.create({
            sender: req.user._id,
            receiver: receiverId,
            course: courseId,
            content
        });

        const fullMessage = await Message.findById(message._id)
            .populate('sender', 'name email avatar')
            .populate('receiver', 'name email avatar');

        res.status(201).json(fullMessage);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Get messages for a conversation
// @route   GET /api/messages/:courseId/:otherUserId
// @access  Private
exports.getMessages = async (req, res) => {
    try {
        const { courseId, otherUserId } = req.params;
        const myId = req.user._id;

        const messages = await Message.find({
            course: courseId,
            $or: [
                { sender: myId, receiver: otherUserId },
                { sender: otherUserId, receiver: myId }
            ]
        })
            .sort({ createdAt: 1 })
            .populate('sender', 'name email avatar')
            .populate('receiver', 'name email avatar');

        res.status(200).json(messages);
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};

// @desc    Get all conversations for the current user
// @route   GET /api/messages/conversations
// @access  Private
exports.getConversations = async (req, res) => {
    try {
        const myId = req.user._id;

        // Find all messages involving the user
        const messages = await Message.find({
            $or: [{ sender: myId }, { receiver: myId }]
        })
            .sort({ createdAt: -1 })
            .populate('sender', 'name email avatar role')
            .populate('receiver', 'name email avatar role')
            .populate('course', 'title');

        // Group by conversation unique key (courseId + otherUserId)
        const conversations = {};

        messages.forEach(msg => {
            const isSender = msg.sender._id.toString() === myId.toString();
            const otherUser = isSender ? msg.receiver : msg.sender;
            const key = `${msg.course._id}-${otherUser._id}`;

            if (!conversations[key]) {
                conversations[key] = {
                    otherUser: {
                        _id: otherUser._id,
                        name: otherUser.name,
                        avatar: otherUser.avatar,
                        role: otherUser.role
                    },
                    course: {
                        _id: msg.course._id,
                        title: msg.course.title
                    },
                    lastMessage: msg.content,
                    lastMessageTime: msg.createdAt,
                    unreadCount: 0 // Could calculate this
                };
            }
        });

        res.status(200).json(Object.values(conversations));
    } catch (error) {
        console.error(error);
        res.status(500).json({ message: 'Server Error' });
    }
};
