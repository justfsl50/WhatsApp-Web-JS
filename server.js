const express = require('express');
const { Client, LocalAuth, MessageMedia } = require('whatsapp-web.js');
const qrcode = require('qrcode-terminal');
const multer = require('multer');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const fs = require('fs-extra');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;
const API_KEY = process.env.API_KEY || 'your-secret-api-key';
const SESSION_PATH = process.env.SESSION_PATH || './session';

// Middleware
app.use(helmet());
app.use(cors());
app.use(morgan('combined'));
app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Multer configuration for file uploads
const storage = multer.memoryStorage();
const upload = multer({ 
  storage: storage,
  limits: {
    fileSize: 50 * 1024 * 1024 // 50MB limit
  }
});

// API Key middleware
const authenticateApiKey = (req, res, next) => {
  const apiKey = req.headers['x-api-key'];
  
  if (!apiKey) {
    return res.status(401).json({ 
      error: 'API key required',
      message: 'Please provide x-api-key header' 
    });
  }
  
  if (apiKey !== API_KEY) {
    return res.status(403).json({ 
      error: 'Invalid API key',
      message: 'The provided API key is not valid' 
    });
  }
  
  next();
};

// WhatsApp Client setup
let client;
let isClientReady = false;
let qrCodeGenerated = false;

const initializeWhatsAppClient = async () => {
  try {
    // Ensure session directory exists
    await fs.ensureDir(SESSION_PATH);
    
    client = new Client({
      authStrategy: new LocalAuth({
        dataPath: SESSION_PATH
      }),
      puppeteer: {
        headless: true,
        args: [
          '--no-sandbox',
          '--disable-setuid-sandbox',
          '--disable-dev-shm-usage',
          '--disable-accelerated-2d-canvas',
          '--no-first-run',
          '--no-zygote',
          '--single-process',
          '--disable-gpu'
        ]
      }
    });

    client.on('qr', (qr) => {
      console.log('\n📱 WhatsApp QR Code Generated!');
      console.log('Please scan the QR code below with your WhatsApp mobile app:\n');
      qrcode.generate(qr, { small: true });
      console.log('\n⏳ Waiting for QR code scan...\n');
      qrCodeGenerated = true;
    });

    client.on('ready', () => {
      console.log('✅ WhatsApp client is ready!');
      isClientReady = true;
      qrCodeGenerated = false;
    });

    client.on('authenticated', () => {
      console.log('🔐 WhatsApp client authenticated successfully');
    });

    client.on('auth_failure', (msg) => {
      console.error('❌ Authentication failed:', msg);
      isClientReady = false;
    });

    client.on('disconnected', (reason) => {
      console.log('🔌 WhatsApp client disconnected:', reason);
      isClientReady = false;
    });

    client.on('message', async (message) => {
      // Log incoming messages (optional)
      console.log(`📨 Received message from ${message.from}: ${message.body}`);
    });

    await client.initialize();
    console.log('🚀 WhatsApp client initialization started...');
    
  } catch (error) {
    console.error('❌ Error initializing WhatsApp client:', error);
  }
};

// Utility functions
const formatPhoneNumber = (phone) => {
  // Remove all non-digit characters
  let cleanPhone = phone.replace(/\D/g, '');
  
  // Add country code if not present (assuming international format)
  if (!cleanPhone.includes('@')) {
    if (cleanPhone.startsWith('0')) {
      cleanPhone = cleanPhone.substring(1);
    }
    cleanPhone = cleanPhone + '@c.us';
  }
  
  return cleanPhone;
};

const logMessage = (type, phone, content, status = 'success', error = null) => {
  const timestamp = new Date().toISOString();
  const logEntry = {
    timestamp,
    type,
    phone,
    content: content.substring(0, 100) + (content.length > 100 ? '...' : ''),
    status,
    error: error ? error.message : null
  };
  
  console.log(`📝 [${timestamp}] ${type.toUpperCase()} - ${phone} - ${status.toUpperCase()}`, 
              error ? `- ERROR: ${error.message}` : '');
};

// Routes

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({
    status: 'ok',
    whatsapp_ready: isClientReady,
    qr_code_needed: qrCodeGenerated,
    timestamp: new Date().toISOString()
  });
});

// Get WhatsApp status
app.get('/status', authenticateApiKey, (req, res) => {
  res.json({
    client_ready: isClientReady,
    qr_code_generated: qrCodeGenerated,
    timestamp: new Date().toISOString(),
    message: isClientReady ? 'WhatsApp client is ready' : 
             qrCodeGenerated ? 'Waiting for QR code scan' : 'Client initializing'
  });
});

// Send text message
app.post('/send-message', authenticateApiKey, async (req, res) => {
  try {
    const { phone, message } = req.body;
    
    if (!phone || !message) {
      return res.status(400).json({
        error: 'Missing required fields',
        message: 'Both phone and message are required'
      });
    }
    
    if (!isClientReady) {
      return res.status(503).json({
        error: 'WhatsApp client not ready',
        message: qrCodeGenerated ? 'Please scan the QR code first' : 'Client is initializing'
      });
    }
    
    const formattedPhone = formatPhoneNumber(phone);
    
    // Send message
    const sentMessage = await client.sendMessage(formattedPhone, message);
    
    logMessage('text', formattedPhone, message);
    
    res.json({
      success: true,
      message: 'Message sent successfully',
      messageId: sentMessage.id._serialized,
      to: formattedPhone,
      timestamp: new Date().toISOString()
    });
    
  } catch (error) {
    console.error('❌ Error sending message:', error);
    logMessage('text', req.body.phone || 'unknown', req.body.message || '', 'error', error);
    
    res.status(500).json({
      error: 'Failed to send message',
      message: error.message,
      timestamp: new Date().toISOString()
    });
  }
});

// Send media message
app.post('/send-media', authenticateApiKey, upload.single('file'), async (req, res) => {
  try {
    const { phone, caption = '', link = '' } = req.body;
    const file = req.file;
    
    if (!phone || !file) {
      return res.status(400).json({
        error: 'Missing required fields',
        message: 'Both phone and file are required'
      });
    }
    
    if (!isClientReady) {
      return res.status(503).json({
        error: 'WhatsApp client not ready',
        message: qrCodeGenerated ? 'Please scan the QR code first' : 'Client is initializing'
      });
    }
    
    const formattedPhone = formatPhoneNumber(phone);
    
    // Create MessageMedia object from buffer
    const media = new MessageMedia(
      file.mimetype,
      file.buffer.toString('base64'),
      file.originalname
    );
    
    // Combine caption with link if both are provided
    let fullCaption = caption;
    if (link && link.trim()) {
      fullCaption = caption ? `${caption}\n\n🔗 ${link}` : `🔗 ${link}`;
    }
    
    // Send media message
    const sentMessage = await client.sendMessage(formattedPhone, media, { 
      caption: fullCaption || undefined 
    });
    
    // If link is provided, also send it as a separate message for better link preview
    if (link && link.trim()) {
      try {
        await client.sendMessage(formattedPhone, link);
        console.log(`🔗 Link sent separately for better preview: ${link}`);
      } catch (linkError) {
        console.warn('⚠️ Failed to send link separately:', linkError.message);
      }
    }
    
    logMessage('media', formattedPhone, `${file.originalname} (${caption}) ${link ? `[${link}]` : ''}`, 'success');
    
    res.json({
      success: true,
      message: 'Media sent successfully',
      messageId: sentMessage.id._serialized,
      to: formattedPhone,
      fileName: file.originalname,
      fileSize: file.size,
      mimeType: file.mimetype,
      caption: caption,
      link: link,
      fullCaption: fullCaption,
      timestamp: new Date().toISOString()
    });
    
  } catch (error) {
    console.error('❌ Error sending media:', error);
    logMessage('media', req.body.phone || 'unknown', 
               req.file ? req.file.originalname : 'unknown file', 'error', error);
    
    res.status(500).json({
      error: 'Failed to send media',
      message: error.message,
      timestamp: new Date().toISOString()
    });
  }
});

// Error handling middleware
app.use((error, req, res, next) => {
  console.error('❌ Unhandled error:', error);
  res.status(500).json({
    error: 'Internal server error',
    message: error.message,
    timestamp: new Date().toISOString()
  });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({
    error: 'Endpoint not found',
    message: `${req.method} ${req.originalUrl} is not a valid endpoint`,
    availableEndpoints: [
      'GET /health',
      'GET /status',
      'POST /send-message',
      'POST /send-media'
    ],
    timestamp: new Date().toISOString()
  });
});

// Graceful shutdown
process.on('SIGINT', async () => {
  console.log('\n🛑 Received SIGINT. Gracefully shutting down...');
  
  if (client) {
    try {
      await client.destroy();
      console.log('✅ WhatsApp client destroyed');
    } catch (error) {
      console.error('❌ Error destroying WhatsApp client:', error);
    }
  }
  
  process.exit(0);
});

process.on('SIGTERM', async () => {
  console.log('\n🛑 Received SIGTERM. Gracefully shutting down...');
  
  if (client) {
    try {
      await client.destroy();
      console.log('✅ WhatsApp client destroyed');
    } catch (error) {
      console.error('❌ Error destroying WhatsApp client:', error);
    }
  }
  
  process.exit(0);
});

// Start server
app.listen(PORT, () => {
  console.log(`🌟 WhatsApp Automation Service started on port ${PORT}`);
  console.log(`🔑 API Key: ${API_KEY}`);
  console.log(`📁 Session Path: ${SESSION_PATH}`);
  console.log(`🌐 Health Check: http://localhost:${PORT}/health`);
  console.log('');
  
  // Initialize WhatsApp client
  initializeWhatsAppClient();
});
