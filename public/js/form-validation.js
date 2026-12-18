document.querySelectorAll('[data-validate]').forEach((form) => {
  form.addEventListener('submit', (event) => {
    const start = form.querySelector('[name="startAt"]');
    const end = form.querySelector('[name="endAt"]');

    if (start && end && start.value && end.value && new Date(end.value) <= new Date(start.value)) {
      end.setCustomValidity('Giờ kết thúc phải sau giờ bắt đầu.');
    } else if (end) {
      end.setCustomValidity('');
    }

    if (!form.checkValidity()) {
      event.preventDefault();
      event.stopPropagation();
      form.classList.add('was-validated');
      return;
    }

    event.preventDefault();
    form.classList.add('was-validated');
    const message = form.querySelector('.form-demo-message');
    if (message) message.classList.remove('d-none');
  });
});
