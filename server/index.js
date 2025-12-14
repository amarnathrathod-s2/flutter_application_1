require('dotenv').config();
const express = require('express');
const bodyParser = require('body-parser');
const axios = require('axios');

const app = express();
app.use(bodyParser.json());

const PORT = process.env.PORT || 8080;
const RPM_PIPELINE = process.env.RPM_PIPELINE_URL || 'https://networking-1i9tqv.readyplayer.me/avatar';
const RPM_API_KEY = process.env.RPM_API_KEY || '';

function findGlbUrl(data) {
  if (!data) return null;
  if (typeof data === 'string') {
    const m = data.match(/https?:\/\/[\S]+?\.glb/);
    return m ? m[0] : null;
  }
  if (Array.isArray(data)) {
    for (const v of data) {
      const f = findGlbUrl(v);
      if (f) return f;
    }
  }
  if (typeof data === 'object') {
    for (const k of Object.keys(data)) {
      const f = findGlbUrl(data[k]);
      if (f) return f;
    }
  }
  return null;
}

app.post('/generate-avatar', async (req, res) => {
  const params = req.body;
  try {
    const headers = { 'Content-Type': 'application/json' };
    if (RPM_API_KEY) headers['Authorization'] = `Bearer ${RPM_API_KEY}`;

    const response = await axios.post(RPM_PIPELINE, params, { headers });

    if (response.status === 401 || response.status === 403) {
      return res.status(401).json({ error: 'authentication_required' });
    }

    if (response.status < 200 || response.status >= 300) {
      return res.status(500).json({ error: `status_${response.status}` });
    }

    const glb = findGlbUrl(response.data) || findGlbUrl(response.data && response.data.url) || null;
    if (!glb) {
      return res.status(500).json({ error: 'no_glb_in_response' });
    }

    return res.json({ glbUrl: glb });
  } catch (err) {
    if (err.response && (err.response.status === 401 || err.response.status === 403)) {
      return res.status(401).json({ error: 'authentication_required' });
    }
    console.error('Error calling RPM:', err.message || err);
    return res.status(500).json({ error: 'server_error', details: err.message });
  }
});

app.get('/', (req, res) => res.send('RPM Avatar Server is running'));

app.listen(PORT, () => console.log(`Avatar server listening on ${PORT}`));
