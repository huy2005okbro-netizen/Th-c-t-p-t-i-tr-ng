const express = require('express');
const { jobs, applications, reports, formatMoney } = require('../data/mock-data');

const router = express.Router();
const regions = ['Khu vực A', 'Khu vực B'];
const categories = ['Bê chuyển đồ', 'Dọn dẹp'];

function render(res, view, pageTitle, extras = {}) {
  res.render(view, { pageTitle, regions, categories, formatMoney, ...extras });
}

router.get('/', (req, res) => render(res, 'home', 'Việc Gần | Việc nhỏ, người gần', { featuredJobs: jobs.filter((job) => job.status === 'OPEN') }));

router.get('/jobs', (req, res) => {
  const query = String(req.query.q || '').trim().toLowerCase();
  const region = String(req.query.region || '');
  const category = String(req.query.category || '');
  const visibleJobs = jobs.filter((job) => job.status === 'OPEN' && (!query || `${job.title} ${job.description}`.toLowerCase().includes(query)) && (!region || job.region === region) && (!category || job.category === category));
  render(res, 'jobs/list', 'Tìm việc gần bạn', { jobs: visibleJobs, filters: { q: req.query.q || '', region, category } });
});

router.get('/jobs/new', (req, res) => render(res, 'jobs/form', 'Đăng việc mới'));
router.get('/jobs/:id', (req, res) => {
  const job = jobs.find((item) => item.id === Number(req.params.id) && item.status !== 'DRAFT');
  if (!job) return res.status(404).render('not-found', { pageTitle: 'Không tìm thấy việc' });
  render(res, 'jobs/detail', job.title, { job });
});

router.get('/register', (req, res) => render(res, 'auth/register', 'Đăng ký'));
router.get('/login', (req, res) => render(res, 'auth/login', 'Đăng nhập'));
router.get('/my/jobs', (req, res) => render(res, 'account/my-jobs', 'Tin của tôi', { jobs: jobs.filter((job) => job.owner === 'Chủ tin') }));
router.get('/my/applications', (req, res) => render(res, 'account/my-applications', 'Đề nghị của tôi', { applications }));
router.get('/admin', (req, res) => render(res, 'admin/dashboard', 'Quản trị viên', { reports }));
router.get('/admin/reports', (req, res) => render(res, 'admin/reports', 'Quản lý phản ánh', { reports }));

router.get('/health', (req, res) => res.json({ status: 'ok', app: 'viec-gan', mode: 'ui-mock' }));

module.exports = router;
