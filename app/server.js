const express = require('express');
const promClient = require('prom-client');

const app = express();
const port = 3000;

// Prometheus registry
const register = new promClient.Registry();
promClient.collectDefaultMetrics({ register });

// Custom metrics
const httpRequestsTotal = new promClient.Counter({
  name: 'http_requests_total',
  help: 'Total HTTP requests',
  labelNames: ['method', 'path', 'status'],
  registers: [register],
});

const httpRequestDuration = new promClient.Histogram({
  name: 'http_request_duration_seconds',
  help: 'HTTP request duration',
  labelNames: ['method', 'path', 'status'],
  buckets: [0.1, 0.5, 1, 2, 5],
  registers: [register],
});

// Middleware for metrics
app.use((req, res, next) => {
  const end = httpRequestDuration.startTimer();
  res.on('finish', () => {
    const labels = { method: req.method, path: req.path, status: res.statusCode };
    httpRequestsTotal.inc(labels);
    end(labels);
  });
  next();
});

// Routes
app.get('/', (req, res) => {
  res.send('Monitoring Stack Sample App');
});

app.get('/metrics', async (req, res) => {
  res.set('Content-Type', register.contentType);
  res.end(await register.metrics());
});

app.get('/load', (req, res) => {
  // Artificial CPU load
  let sum = 0;
  for (let i = 0; i < 1e7; i++) {
    sum += Math.sqrt(i);
  }
  res.send(`CPU spike generated: sum=${sum}`);
});

app.get('/error', (req, res) => {
  res.status(500).send('Simulated Internal Server Error');
});

app.listen(port, () => {
  console.log(`App listening at http://localhost:${port}`);
});
