const jobs = [
  {
    id: 1,
    title: 'Bê 4 thùng đồ nhẹ',
    category: 'Bê chuyển đồ',
    region: 'Khu vực A',
    schedule: '10/01/2027, 08:00 – 09:00',
    reward: 100000,
    status: 'OPEN',
    description: 'Cần một người hỗ trợ bê 4 thùng đồ nhẹ trong khoảng một giờ.',
    owner: 'Chủ tin',
    applications: 2
  },
  {
    id: 2,
    title: 'Dọn dẹp góc làm việc',
    category: 'Dọn dẹp',
    region: 'Khu vực B',
    schedule: '12/01/2027, 14:00 – 16:00',
    reward: 160000,
    status: 'OPEN',
    description: 'Dọn dẹp và sắp xếp lại góc làm việc. Dụng cụ cơ bản đã chuẩn bị.',
    owner: 'Minh Anh',
    applications: 1
  },
  {
    id: 3,
    title: 'Phân loại sách cũ',
    category: 'Dọn dẹp',
    region: 'Khu vực A',
    schedule: '15/01/2027, 09:00 – 11:00',
    reward: 180000,
    status: 'DRAFT',
    description: 'Sắp xếp sách theo nhóm chủ đề tại khu vực A.',
    owner: 'Chủ tin',
    applications: 0
  }
];

const applications = [
  { jobId: 1, jobTitle: 'Bê 4 thùng đồ nhẹ', owner: 'Chủ tin', region: 'Khu vực A', status: 'PENDING', sentAt: '08/12/2026', message: 'Tôi có thể hỗ trợ đúng giờ.' },
  { jobId: 2, jobTitle: 'Dọn dẹp góc làm việc', owner: 'Minh Anh', region: 'Khu vực B', status: 'WITHDRAWN', sentAt: '06/12/2026', message: 'Tôi đã rút đề nghị này.' }
];

const reports = [
  { id: 21, subject: 'Tin #18: Cần dọn dẹp gấp', reporter: 'Hà', status: 'NEW', createdAt: '08/12/2026', reason: 'Nội dung cần được kiểm tra lại.' },
  { id: 20, subject: 'Tài khoản: Phương', reporter: 'Minh', status: 'RESOLVED', createdAt: '06/12/2026', reason: 'Đã xử lý và lưu nhật ký.' }
];

function formatMoney(value) {
  return new Intl.NumberFormat('vi-VN').format(value) + ' đ';
}

module.exports = { jobs, applications, reports, formatMoney };
