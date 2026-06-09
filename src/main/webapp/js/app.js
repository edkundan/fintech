document.addEventListener('DOMContentLoaded', () => {
    
    // 1. Auto-dismiss alerts after 5 seconds
    const alerts = document.querySelectorAll('.error-alert, .success-alert');
    alerts.forEach(alert => {
        setTimeout(() => {
            alert.style.transition = 'opacity 0.6s ease, transform 0.6s ease';
            alert.style.opacity = '0';
            alert.style.transform = 'translateY(-10px)';
            setTimeout(() => {
                alert.remove();
            }, 600);
        }, 5000);
    });

    // 2. Delete Confirmation dialog
    const deleteButtons = document.querySelectorAll('.action-icon.delete, .item-action-icon.delete');
    deleteButtons.forEach(btn => {
        btn.addEventListener('click', (e) => {
            const confirmed = confirm('Are you sure you want to permanently delete this transaction?');
            if (!confirmed) {
                e.preventDefault();
            }
        });
    });

    // 3. Dynamic Category Filtering on transaction forms (works for both quick-add and full edit forms)
    const typeSelect = document.getElementById('type');
    const categorySelect = document.getElementById('category');

    if (typeSelect && categorySelect) {
        const categories = {
            INCOME: [
                { value: 'Salary', text: '💼 Salary' },
                { value: 'Investment', text: '📈 Investment' },
                { value: 'Others', text: '🔍 Others' }
            ],
            EXPENSE: [
                { value: 'Food', text: '🍔 Food & Dining' },
                { value: 'Rent', text: '🏠 Rent & Housing' },
                { value: 'Utilities', text: '⚡ Utilities & Bills' },
                { value: 'Leisure', text: '🍿 Leisure & Entertainment' },
                { value: 'Others', text: '🔍 Others' }
            ]
        };

        const updateCategories = () => {
            const selectedType = typeSelect.value;
            const currentSelected = categorySelect.getAttribute('data-selected') || '';
            
            // Clear existing options
            categorySelect.innerHTML = '';

            const available = categories[selectedType] || [];
            available.forEach(cat => {
                const opt = document.createElement('option');
                opt.value = cat.value;
                opt.textContent = cat.text;
                if (cat.value === currentSelected) {
                    opt.selected = true;
                }
                categorySelect.appendChild(opt);
            });
        };

        // Initialize lists on load
        updateCategories();

        // Listen for changes on transaction type selection
        typeSelect.addEventListener('change', updateCategories);
    }

    // 4. Inline Monthly Budget Form toggles
    const budgetTrigger = document.getElementById('budget-edit-trigger');
    const budgetCancel = document.getElementById('budget-edit-cancel');
    const budgetContainer = document.getElementById('budget-edit-container');

    if (budgetTrigger && budgetContainer && budgetCancel) {
        budgetTrigger.addEventListener('click', () => {
            budgetContainer.style.display = 'block';
            budgetTrigger.style.display = 'none';
        });

        budgetCancel.addEventListener('click', () => {
            budgetContainer.style.display = 'none';
            budgetTrigger.style.display = 'inline-block';
        });
    }
});
