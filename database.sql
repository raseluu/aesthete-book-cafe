CREATE DATABASE IF NOT EXISTS aesthete_book_cafe;
USE aesthete_book_cafe;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    bio TEXT,
    is_verified BOOLEAN DEFAULT FALSE,
    verification_token VARCHAR(100),
    reset_token VARCHAR(100),
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_username (username),
    INDEX idx_created_at (created_at)
);

-- Books table
CREATE TABLE IF NOT EXISTS books (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    author VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    image_url VARCHAR(500),
    category VARCHAR(50),
    is_featured BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_featured (is_featured),
    INDEX idx_created_at (created_at)
);

-- Events table
CREATE TABLE IF NOT EXISTS events (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    event_date DATE NOT NULL,
    event_time TIME NOT NULL,
    venue VARCHAR(200),
    price DECIMAL(10,2) DEFAULT 0,
    image_url VARCHAR(500),
    max_participants INT,
    current_participants INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_event_date (event_date),
    INDEX idx_upcoming (event_date),
    INDEX idx_created_at (created_at)
);

-- Event Registrations
CREATE TABLE IF NOT EXISTS event_registrations (
    id INT PRIMARY KEY AUTO_INCREMENT,
    event_id INT,
    user_id INT,
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('pending', 'confirmed', 'cancelled') DEFAULT 'confirmed',
    FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_event_user (event_id, user_id),
    INDEX idx_user (user_id),
    INDEX idx_registration_date (registration_date)
);

-- Contact Messages
CREATE TABLE IF NOT EXISTS contact_messages (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    subject VARCHAR(200),
    message TEXT NOT NULL,
    phone VARCHAR(20),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_is_read (is_read),
    INDEX idx_created_at (created_at)
);

-- Menu Items (New table for menu page)
CREATE TABLE IF NOT EXISTS menu_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category ENUM('coffee', 'tea', 'food', 'pastry', 'dessert', 'specialty', 'alcohol') NOT NULL,
    image_url VARCHAR(500),
    is_featured BOOLEAN DEFAULT FALSE,
    is_available BOOLEAN DEFAULT TRUE,
    tags JSON,
    nutritional_info JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_featured (is_featured),
    INDEX idx_available (is_available)
);

-- Orders (For menu cart system)
CREATE TABLE IF NOT EXISTS orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    order_number VARCHAR(50) UNIQUE NOT NULL,
    items JSON NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'preparing', 'ready', 'completed', 'cancelled') DEFAULT 'pending',
    order_type ENUM('dine-in', 'takeaway') DEFAULT 'dine-in',
    special_instructions TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_order_number (order_number),
    INDEX idx_status (status),
    INDEX idx_created_at (created_at)
);

-- Table Bookings (For menu booking system)
CREATE TABLE IF NOT EXISTS table_bookings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    booking_date DATE NOT NULL,
    booking_time TIME NOT NULL,
    num_guests INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    customer_phone VARCHAR(20) NOT NULL,
    customer_email VARCHAR(100),
    special_requests TEXT,
    status ENUM('pending', 'confirmed', 'cancelled', 'completed') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_booking_date (booking_date),
    INDEX idx_status (status),
    INDEX idx_user_id (user_id)
);

-- User Settings (For dashboard settings)
CREATE TABLE IF NOT EXISTS user_settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    email_notifications JSON DEFAULT ('{"events": true, "news": true, "messages": true}'),
    privacy_settings JSON DEFAULT ('{"show_profile": true, "show_events": true}'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Activity Log (For dashboard activity)
CREATE TABLE IF NOT EXISTS activity_log (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    activity_type VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    ip_address VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_activity_type (activity_type),
    INDEX idx_created_at (created_at)
);

-- Insert admin user (password: admin123)
-- You need to generate the hash using PHP: password_hash('admin123', PASSWORD_DEFAULT)
-- For now, use this placeholder (replace with actual hash in production)
INSERT INTO users (username, email, password, full_name, is_verified, is_admin) 
VALUES ('admin', 'admin@aesthetebookcafe.com', '$2y$10$YourGeneratedHashHere', 'Administrator', TRUE, TRUE);

-- Insert sample books
INSERT INTO books (title, author, description, price, category, is_featured, image_url) VALUES
('The Midnight Library', 'Matt Haig', 'A novel about all the choices that go into a life well lived.', 24.99, 'Fiction', TRUE, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80'),
('Klara and the Sun', 'Kazuo Ishiguro', 'From the bestselling author of Never Let Me Go.', 26.95, 'Science Fiction', TRUE, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80'),
('The Psychology of Money', 'Morgan Housel', 'Timeless lessons on wealth, greed, and happiness.', 19.99, 'Non-Fiction', FALSE, 'https://images.unsplash.com/photo-1541963463532-d68292c34b19?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80'),
('Project Hail Mary', 'Andy Weir', 'A lone astronaut must save the earth from disaster.', 28.99, 'Science Fiction', FALSE, 'https://images.unsplash.com/photo-1532012197267-da84d127e765?ixlib=rb-4.0.3&auto=format&fit=crop&w=600&q=80');

-- Insert sample events
INSERT INTO events (title, description, event_date, event_time, venue, price, max_participants) VALUES
('Book Club: The Midnight Library', 'Join our monthly book club discussion of Matt Haig''s "The Midnight Library". Refreshments provided.', '2024-03-15', '18:00:00', 'Main Reading Room', 0, 20),
('Poetry Reading Night', 'An evening of poetry readings by local poets. Open mic session included.', '2024-03-20', '19:30:00', 'Cafe Lounge', 5.00, 30),
('Author Meet & Greet', 'Meet bestselling authors and get your books signed.', '2024-03-25', '16:00:00', 'Event Hall', 15.00, 50),
('Creative Writing Workshop', 'Learn the fundamentals of creative writing with published author Michael Chen.', '2024-04-05', '14:00:00', 'Workshop Room', 25.00, 15);

-- Insert sample menu items
INSERT INTO menu_items (name, description, price, category, is_featured, tags) VALUES
('Single Origin Espresso', 'Our signature espresso blend with notes of dark chocolate and caramel.', 3.50, 'coffee', TRUE, '["espresso", "strong", "hot"]'),
('Traditional Cappuccino', 'Equal parts espresso, steamed milk, and velvety microfoam.', 4.75, 'coffee', TRUE, '["espresso", "classic", "hot"]'),
('Ethiopian Pour Over', 'Light roast Ethiopian Yirgacheffe with floral notes.', 5.25, 'coffee', FALSE, '["pour over", "light roast", "hot"]'),
('Earl Grey Supreme', 'Black tea scented with oil of bergamot.', 4.50, 'tea', FALSE, '["black tea", "classic", "hot"]'),
('Butter Croissant', 'Traditional French croissant with 27 layers of butter and dough.', 3.95, 'pastry', TRUE, '["pastry", "french", "buttery"]'),
('Caprese Panini', 'Fresh mozzarella, tomato, basil pesto on ciabatta.', 9.95, 'food', FALSE, '["panini", "vegetarian", "italian"]');

-- Insert sample contact message
INSERT INTO contact_messages (name, email, subject, message, phone) VALUES
('John Doe', 'john@example.com', 'Book Inquiry', 'Do you have The Midnight Library in stock?', '123-456-7890');

-- Insert sample user settings
INSERT INTO user_settings (user_id, email_notifications, privacy_settings) 
VALUES (1, '{"events": true, "news": true, "messages": true}', '{"show_profile": true, "show_events": true}');