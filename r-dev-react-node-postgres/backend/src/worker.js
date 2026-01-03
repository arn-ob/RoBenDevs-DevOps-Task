require('dotenv').config();
const { Worker } = require('bullmq');
const IORedis = require('ioredis');

const connection = new IORedis({
  host: process.env.REDIS_HOST,
  port: process.env.REDIS_PORT,
  password: process.env.REDIS_PASSWORD,
  maxRetriesPerRequest: null,
});

// Create worker for your queue
const worker = new Worker('your-queue-name', async (job) => {
  // Process your job here
  console.log(`Processing job ${job.id}`);
  // Your job processing logic
  return { result: 'success' };
}, { connection });

worker.on('completed', (job) => {
  console.log(`Job ${job.id} completed`);
});

worker.on('failed', (job, err) => {
  console.error(`Job ${job.id} failed:`, err);
});

console.log('BullMQ Worker started');