const express = require('express');
const axios = require('axios');
const path = require('path');

const app = express();
const PORT = process.env.PORT || 3000;
const BACKEND_URL = process.env.BACKEND_URL || 'http://localhost:5000';

app.use(express.urlencoded({ extended: true }));
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// ALB / Docker health check
app.get('/health', (req, res) => {
    res.status(200).json({ status: 'healthy', service: 'express-frontend' });
});

// Live Flask backend status check for the UI pill
app.get('/backend-status', async (req, res) => {
    try {
        const response = await axios.get(`${BACKEND_URL}/`, { proxy: false, timeout: 3000 });
        res.json({
            connected: true,
            host: response.data.host || null,
            total_submissions: response.data.total_submissions ?? 0,
            backend: response.data
        });
    } catch (error) {
        res.status(503).json({ connected: false, error: error.message });
    }
});

// Fetch recent submissions from Flask backend
app.get('/submissions', async (req, res) => {
    try {
        const response = await axios.get(`${BACKEND_URL}/submissions`, { proxy: false, timeout: 3000 });
        res.json(response.data);
    } catch (error) {
        res.status(503).json({ count: 0, submissions: [], error: error.message });
    }
});

// Serve the modernized form
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

// Forward form submission to Flask (supports AJAX JSON + classic HTML POST)
app.post('/submit', async (req, res) => {
    const wantsJson = req.headers.accept && req.headers.accept.includes('application/json');
    try {
        const { name, email, role, message } = req.body;
        const response = await axios.post(
            `${BACKEND_URL}/submit`,
            { name, email, role, message },
            { proxy: false, timeout: 5000 }
        );

        if (wantsJson) {
            return res.status(response.status).json(response.data);
        }

        res.send(`<h2>Response from Flask Backend:</h2><pre>${JSON.stringify(response.data, null, 2)}</pre><a href="/">Go Back</a>`);
    } catch (error) {
        console.error('Error connecting to Flask:', error.message);
        const status = error.response ? error.response.status : 500;
        const errPayload = error.response ? error.response.data : { error: error.message };

        if (wantsJson) {
            return res.status(status).json(errPayload);
        }

        res.status(status).send(`<h2>Error connecting to Flask Backend</h2><p>${error.message}</p><a href="/">Go Back</a>`);
    }
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`Express Frontend running on http://0.0.0.0:${PORT} -> ${BACKEND_URL}`);
});
