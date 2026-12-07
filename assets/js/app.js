(function () {
  'use strict';

  document.addEventListener('click', function (e) {
    const tabBtn = e.target.closest('[data-tab-target]');
    if (tabBtn) {
      const group = tabBtn.closest('[data-tab-group]') || document;
      const targetId = tabBtn.getAttribute('data-tab-target');

      group.querySelectorAll('[data-tab-target]').forEach(function (b) {
        b.classList.toggle('active', b === tabBtn);
      });
      group.querySelectorAll('.tab-panel').forEach(function (panel) {
        panel.classList.toggle('active', panel.id === targetId);
      });
    }

    const openBtn = e.target.closest('[data-modal-open]');
    if (openBtn) {
      const id = openBtn.getAttribute('data-modal-open');
      const modal = document.getElementById(id);
      if (modal) modal.classList.add('open');
    }

    const closeBtn = e.target.closest('[data-modal-close]');
    if (closeBtn) {
      const modal = closeBtn.closest('.modal-backdrop');
      if (modal) modal.classList.remove('open');
    }

    if (e.target.classList.contains('modal-backdrop')) {
      e.target.classList.remove('open');
    }

    const alertClose = e.target.closest('.alert-close');
    if (alertClose) {
      const alertBox = alertClose.closest('.alert');
      if (alertBox) alertBox.remove();
    }
  });

  document.addEventListener('keydown', function (e) {
    if (e.key === 'Escape') {
      document.querySelectorAll('.modal-backdrop.open').forEach(function (m) {
        m.classList.remove('open');
      });
    }
  });

  window.filterTableRows = function (inputEl, tableSelector) {
    const q = (inputEl.value || '').toLowerCase().trim();
    const rows = document.querySelectorAll(tableSelector + ' tbody tr');
    rows.forEach(function (row) {
      const text = row.textContent.toLowerCase();
      row.style.display = text.indexOf(q) !== -1 ? '' : 'none';
    });
  };
})();
