// Main JavaScript file for Aesthete Book Cafe

// API Base URL
const API_BASE_URL = 'http://localhost/aesthete-book-cafe/api';

// Check if user is logged in
function isLoggedIn() {
    return localStorage.getItem('token') !== null;
}

// Check if user is admin
function isAdmin() {
    return localStorage.getItem('isAdmin') === 'true';
}

// Get user data from localStorage
function getUserData() {
    return {
        id: localStorage.getItem('userId'),
        username: localStorage.getItem('username'),
        email: localStorage.getItem('email'),
        isAdmin: localStorage.getItem('isAdmin')
    };
}

// Load component dynamically (header, footer, etc.)
async function loadComponent(elementId, filePath) {
    try {
        const response = await fetch(filePath);
        const html = await response.text();
        document.getElementById(elementId).innerHTML = html;
        
        // Update navigation based on login status
        updateNavigation();
    } catch (error) {
        console.error('Error loading component:', error);
    }
}

// Update navigation based on user login status
function updateNavigation() {
    const authButtons = document.querySelector('.auth-buttons');
    if (!authButtons) return;
    
    if (isLoggedIn()) {
        const user = getUserData();
        authButtons.innerHTML = `
            <span style="margin-right: 10px;">Welcome, ${user.username}</span>
            <a href="dashboard.html" class="btn btn-outline">Dashboard</a>
            <button onclick="logout()" class="btn btn-primary">Logout</button>
        `;
    } else {
        authButtons.innerHTML = `
            <a href="login.html" class="btn btn-outline">Login</a>
            <a href="register.html" class="btn btn-primary">Register</a>
        `;
    }
}

// Show notification
function showNotification(message, type = 'success', duration = 3000) {
    // Remove existing notifications
    const existingNotifications = document.querySelectorAll('.notification');
    existingNotifications.forEach(notif => notif.remove());
    
    // Create new notification
    const notification = document.createElement('div');
    notification.className = `notification ${type}`;
    notification.textContent = message;
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        padding: 15px 25px;
        border-radius: 4px;
        color: white;
        background: ${type === 'success' ? '#4CAF50' : '#f44336'};
        z-index: 1001;
        animation: slideIn 0.3s ease;
    `;
    
    document.body.appendChild(notification);
    
    // Add animation styles
    const style = document.createElement('style');
    style.textContent = `
        @keyframes slideIn {
            from { transform: translateX(100%); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }
    `;
    document.head.appendChild(style);
    
    // Remove notification after duration
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s ease forwards';
        
        // Add slideOut animation
        const slideOutStyle = document.createElement('style');
        slideOutStyle.textContent = `
            @keyframes slideOut {
                from { transform: translateX(0); opacity: 1; }
                to { transform: translateX(100%); opacity: 0; }
            }
        `;
        document.head.appendChild(slideOutStyle);
        
        setTimeout(() => notification.remove(), 300);
    }, duration);
}

// Handle API errors
function handleApiError(error) {
    console.error('API Error:', error);
    showNotification(error.message || 'An error occurred', 'error');
}

// Logout function
function logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('userId');
    localStorage.removeItem('username');
    localStorage.removeItem('email');
    localStorage.removeItem('isAdmin');
    
    showNotification('Logged out successfully');
    setTimeout(() => {
        window.location.href = 'index.html';
    }, 1000);
}

// Format date
function formatDate(dateString) {
    const date = new Date(dateString);
    return date.toLocaleDateString('en-US', {
        weekday: 'long',
        year: 'numeric',
        month: 'long',
        day: 'numeric'
    });
}

// Format time
function formatTime(timeString) {
    const [hours, minutes] = timeString.split(':');
    const hour = parseInt(hours);
    const ampm = hour >= 12 ? 'PM' : 'AM';
    const formattedHour = hour % 12 || 12;
    return `${formattedHour}:${minutes} ${ampm}`;
}

// Format currency
function formatCurrency(amount) {
    return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD'
    }).format(amount);
}

// Validate email
function validateEmail(email) {
    const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return re.test(email);
}

// Validate phone
function validatePhone(phone) {
    const re = /^[\+]?[1-9][\d]{0,15}$/;
    return re.test(phone);
}

// Redirect if not logged in
function requireAuth() {
    if (!isLoggedIn()) {
        showNotification('Please login to access this page', 'error');
        setTimeout(() => {
            window.location.href = 'login.html';
        }, 1500);
        return false;
    }
    return true;
}

// Redirect if not admin
function requireAdmin() {
    if (!isLoggedIn()) {
        showNotification('Please login to access this page', 'error');
        setTimeout(() => {
            window.location.href = 'login.html';
        }, 1500);
        return false;
    }
    
    if (!isAdmin()) {
        showNotification('Access denied. Admin privileges required.', 'error');
        setTimeout(() => {
            window.location.href = 'dashboard.html';
        }, 1500);
        return false;
    }
    
    return true;
}

// Initialize page
document.addEventListener('DOMContentLoaded', function() {
    // Check if we're on an admin page
    if (window.location.pathname.includes('/admin/')) {
        requireAdmin();
    }
    
    // Check if we're on a protected page (dashboard)
    if (window.location.pathname.includes('dashboard.html')) {
        requireAuth();
    }
});

// Load HTML component
async function loadComponent(elementId, filePath) {
    try {
        const response = await fetch(filePath);
        if (!response.ok) throw new Error(`Failed to load ${filePath}`);
        const html = await response.text();
        document.getElementById(elementId).innerHTML = html;
        
        // Execute any scripts in the component
        const scripts = document.getElementById(elementId).querySelectorAll('script');
        scripts.forEach(script => {
            const newScript = document.createElement('script');
            newScript.textContent = script.textContent;
            document.body.appendChild(newScript).remove();
        });
        
        // Update navigation if header was loaded
        if (elementId === 'header-container') {
            updateNavigation();
        }
    } catch (error) {
        console.error(`Error loading component ${filePath}:`, error);
        document.getElementById(elementId).innerHTML = 
            `<div class="error">Error loading component: ${error.message}</div>`;
    }
}

// Update navigation highlighting
function updateNavigation() {
    const currentPage = window.location.pathname.split('/').pop();
    const navLinks = document.querySelectorAll('.nav-link');
    
    navLinks.forEach(link => {
        const linkPage = link.getAttribute('href');
        if (linkPage === currentPage || 
            (currentPage === '' && linkPage === 'index.html') ||
            (currentPage === 'index.html' && linkPage === 'index.html')) {
            link.classList.add('active');
        } else {
            link.classList.remove('active');
        }
    });
}

// Initialize page
document.addEventListener('DOMContentLoaded', function() {
    // Load header and footer if containers exist
    if (document.getElementById('header-container')) {
        loadComponent('header-container', 'components/header.html');
    }
    if (document.getElementById('footer-container')) {
        loadComponent('footer-container', 'components/footer.html');
    }
    
    // Check if we're on an admin page
    if (window.location.pathname.includes('/admin/')) {
        requireAdmin();
    }
    
    // Check if we're on a protected page
    if (window.location.pathname.includes('dashboard.html') || 
        window.location.pathname.includes('admin/')) {
        if (!requireAuth()) return;
    }
    
    updateNavigation();
});