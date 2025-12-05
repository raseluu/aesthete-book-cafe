DROP DATABASE IF EXISTS aesthete_book_cafe;
CREATE DATABASE aesthete_book_cafe CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE aesthete_book_cafe;

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- Users table
CREATE TABLE users (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Books table
CREATE TABLE books (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Events table
CREATE TABLE events (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Event Registrations
CREATE TABLE event_registrations (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Contact Messages
CREATE TABLE contact_messages (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Menu Items
CREATE TABLE menu_items (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Orders
CREATE TABLE orders (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table Bookings
CREATE TABLE table_bookings (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- User Settings
CREATE TABLE user_settings (
    id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    email_notifications JSON DEFAULT ('{"events": true, "news": true, "messages": true}'),
    privacy_settings JSON DEFAULT ('{"show_profile": true, "show_events": true}'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Activity Log
CREATE TABLE activity_log (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insert admin user (password: admin123)
INSERT INTO users (username, email, password, full_name, is_verified, is_admin) 
VALUES ('admin', 'admin@aesthetebookcafe.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrator', TRUE, TRUE);

-- Insert Sample Books (Prices in BDT)
INSERT INTO books (title, author, description, price, category, is_featured, image_url) VALUES
('পদ্মা নদীর মাঝি', 'মানিক বন্দ্যোপাধ্যায়', 'পদ্মা নদীর জেলেদের জীবন নিয়ে রচিত এক কালজয়ী উপন্যাস। গ্রামীণ বাংলার সংগ্রাম, স্বপ্ন এবং কঠোর বাস্তবতাকে গভীর মানবিকতার সাথে তুলে ধরা হয়েছে।', 350.00, 'Fiction', TRUE, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('লালসালু', 'সৈয়দ ওয়ালীউল্লাহ', 'গ্রামীণ বাংলাদেশে ধর্মীয় শোষণ ও কুসংস্কার নিয়ে লেখা এক শক্তিশালী উপন্যাস। মজিদ নামের এক চালাক বহিরাগত কীভাবে ভুয়া মাজার প্রতিষ্ঠা করে গ্রামের উপর নিয়ন্ত্রণ স্থাপন করে তা দেখানো হয়েছে।', 280.00, 'Fiction', TRUE, 'https://images.unsplash.com/photo-1512820790803-83ca734da794?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('পথের পাঁচালী', 'বিভূতিভূষণ বন্দ্যোপাধ্যায়', 'গ্রামীণ বাংলায় বেড়ে ওঠা অপু ও দুর্গার হৃদয়স্পর্শী গল্প। শৈশব, পারিবারিক বন্ধন, দারিদ্র্য এবং স্বপ্নের এক কালজয়ী উপাখ্যান।', 320.00, 'Fiction', TRUE, 'https://images.unsplash.com/photo-1524995997946-a1c2e315a42f?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('নন্দিত নরকে', 'হুমায়ূন আহমেদ', 'প্রেম, দর্শন এবং অতিপ্রাকৃত উপাদানের এক অনন্য মিশ্রণ। বাংলাদেশের সবচেয়ে প্রিয় লেখকের এই উপন্যাসে প্রেম, ভাগ্য এবং পরকাল নিয়ে অনন্য বর্ণনা রয়েছে।', 450.00, 'Fiction', TRUE, 'https://images.unsplash.com/photo-1543002588-bfa74002ed7e?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('মেঘের উপরে বাড়ি', 'মুহম্মদ জাফর ইকবাল', 'মেঘের উপরে একটি বাড়ি নিয়ে লেখা এক বিজ্ঞান কল্পকাহিনী। তরুণদের জন্য লেখা এই কল্পনাপ্রবণ গল্পে রয়েছে অ্যাডভেঞ্চার, বন্ধুত্ব এবং বিস্ময়।', 380.00, 'Science Fiction', FALSE, 'https://images.unsplash.com/photo-1532012197267-da84d127e765?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('রূপালি দ্বীপের রাজা', 'হুমায়ূন আহমেদ', 'সোনালী সৈকতের এক রহস্যময় দ্বীপ নিয়ে অ্যাডভেঞ্চার গল্প। হুমায়ূন আহমেদের যাদুকরী গল্প বলার ক্ষমতা সব বয়সের পাঠকদের মুগ্ধ করে।', 420.00, 'Adventure', FALSE, 'https://images.unsplash.com/photo-1519682337058-a94d519337bc?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('শুভ্র', 'হুমায়ূন আহমেদ', 'বিখ্যাত গোয়েন্দা চরিত্র শুভ্রর রোমাঞ্চকর সিরিজ। এই প্রতিভাবান গোয়েন্দার রহস্য সমাধানের দুঃসাহসিক অভিযান।', 390.00, 'Mystery', FALSE, 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?ixlib=rb-4.0. 3&auto=format&fit=crop&w=400&q=80'),

('চাঁদের পাহাড়', 'বিভূতিভূষণ বন্দ্যোপাধ্যায়', 'আফ্রিকায় এক বাঙালি যুবকের রোমাঞ্চকর যাত্রার উপন্যাস। বিপদ, রহস্য এবং অভিযানে ভরপুর এই ক্লাসিক অ্যাডভেঞ্চার গল্প।', 410.00, 'Adventure', FALSE, 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('The Midnight Library', 'Matt Haig', 'Between life and death there is a library. Every book provides a chance to try another life you could have lived. A profound exploration of choices and regrets. ', 650.00, 'Fiction', TRUE, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('Atomic Habits', 'James Clear', 'An easy and proven way to build good habits and break bad ones.  Tiny changes, remarkable results.', 580.00, 'Non-Fiction', TRUE, 'https://images.unsplash.com/photo-1589829085413-56de8ae18c73?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('The Psychology of Money', 'Morgan Housel', 'Timeless lessons on wealth, greed, and happiness. Doing well with money is about how you behave. ', 520.00, 'Non-Fiction', TRUE, 'https://images.unsplash.com/photo-1541963463532-d68292c34b19?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('Project Hail Mary', 'Andy Weir', 'A lone astronaut must save the earth from disaster. An unforgettable interstellar adventure.', 750.00, 'Science Fiction', FALSE, 'https://images.unsplash.com/photo-1532012197267-da84d127e765?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('Sapiens', 'Yuval Noah Harari', 'A brief history of humankind from the Stone Age to the Silicon Age. ', 680.00, 'Non-Fiction', FALSE, 'https://images.unsplash.com/photo-1457369804613-52c61a468e7d?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('The Silent Patient', 'Alex Michaelides', 'A shocking psychological thriller that will keep you guessing until the end.', 560.00, 'Mystery', FALSE, 'https://images.unsplash.com/photo-1543002588-bfa74002ed7e?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('Educated', 'Tara Westover', 'A memoir about the transformative power of education and self-invention.', 620.00, 'Biography', FALSE, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('1984', 'George Orwell', 'A chilling prophecy about surveillance and totalitarianism.', 480.00, 'Fiction', FALSE, 'https://images.unsplash.com/photo-1495446815901-a7297e633e8d?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('The Alchemist', 'Paulo Coelho', 'A timeless tale of self-discovery and following your dreams.', 420.00, 'Fiction', FALSE, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('Thinking Fast and Slow', 'Daniel Kahneman', 'A groundbreaking tour of the mind and how we think.', 720.00, 'Non-Fiction', FALSE, 'https://images.unsplash.com/photo-1457369804613-52c61a468e7d?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80'),

('The Kite Runner', 'Khaled Hosseini', 'A powerful story of friendship, betrayal, and redemption.', 540.00, 'Fiction', FALSE, 'https://images.unsplash.com/photo-1544947950-fa07a98d237f?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&q=80');

-- Insert Sample Events (Prices in BDT)
INSERT INTO events (title, description, event_date, event_time, venue, price, max_participants, image_url) VALUES
('বইয়ের আড্ডা: বাংলা সাহিত্য', 'ক্লাসিক বাংলা সাহিত্য নিয়ে আলোচনায় আমাদের সাথে যোগ দিন। রবীন্দ্রনাথ ঠাকুর, কাজী নজরুল ইসলাম এবং আধুনিক বাংলাদেশী লেখকদের কাজ নিয়ে আলোচনা করব। চা ও নাস্তা পরিবেশন করা হবে।', '2025-12-12', '17:00:00', 'Main Reading Room', 0.00, 25, 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('হুমায়ূন আহমেদ শ্রদ্ধাঞ্জলি সন্ধ্যা', 'বাংলাদেশের সবচেয়ে প্রিয় লেখক হুমায়ূন আহমেদের কাজের প্রতি উৎসর্গীকৃত একটি সন্ধ্যা। আপনার প্রিয় গল্প শেয়ার করুন এবং তাঁর সাহিত্যিক উত্তরাধিকার উদযাপন করুন।', '2025-12-18', '18:30:00', 'Cafe Lounge', 150.00, 30, 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('কবিতা আবৃত্তি: রবীন্দ্র-নজরুল জয়ন্তী', 'আমাদের সর্বশ্রেষ্ঠ কবিদের কাজ উদযাপন করুন। রবীন্দ্রনাথ ঠাকুর এবং কাজী নজরুল ইসলামের প্রিয় কবিতা আবৃত্তি করুন। সকল কবিতা প্রেমীদের জন্য ওপেন মাইক।', '2025-12-21', '19:00:00', 'Event Hall', 100.00, 40, 'https://images.unsplash.com/photo-1455390582262-044cdead277a?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('Book Club: The Midnight Library', 'Matt Haig এর The Midnight Library নিয়ে মাসিক বুক ক্লাব আলোচনা। পছন্দ, অনুশোচনা এবং সমান্তরাল জীবনের থিম অন্বেষণ করুন।', '2025-12-15', '18:00:00', 'Main Reading Room', 0.00, 20, 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('লেখক সাক্ষাৎ - স্থানীয় লেখকগণ', 'উদীয়মান বাংলাদেশী লেখকদের সাথে দেখা করুন এবং আপনার বই সাইন করান। তাদের লেখার যাত্রা শুনুন এবং বাংলাদেশী সাহিত্যের নতুন কণ্ঠস্বর আবিষ্কার করুন।', '2025-12-28', '16:00:00', 'Event Hall', 200.00, 50, 'https://images.unsplash. com/photo-1519682337058-a94d519337bc?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('সৃজনশীল লেখা কর্মশালা (বাংলা)', 'বাংলায় সৃজনশীল লেখার মৌলিক বিষয় শিখুন। ছোট গল্প থেকে উপন্যাস পর্যন্ত, আপনার গল্প জীবন্ত করার কৌশল আবিষ্কার করুন।', '2026-01-05', '14:00:00', 'Workshop Room', 500.00, 15, 'https://images.unsplash.com/photo-1455390582262-044cdead277a?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('একুশে বইমেলা পরিকল্পনা', 'একুশে বইমেলা ২০২৬ এর জন্য প্রস্তুত হন!  কোন বই খুঁজতে হবে, প্রিয় লেখক এবং আমাদের গ্রুপ ভিজিট পরিকল্পনা আলোচনা করতে আমাদের সাথে যোগ দিন।', '2026-01-15', '17:30:00', 'Cafe Lounge', 0.00, 35, 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'),

('শিশুদের জন্য গল্প বলার রাত', 'ঠাকুরমার ঝুলি, উপেন্দ্র কিশোর এবং আধুনিক বাংলাদেশী শিশু গল্পের বিশেষ গল্প বলার অধিবেশন। শিশুদের কার্যক্রম ও নাস্তা অন্তর্ভুক্ত।', '2025-12-22', '15:00:00', 'Children Corner', 250.00, 30, 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570?ixlib=rb-4.0. 3&auto=format&fit=crop&w=800&q=80');

-- Insert Sample Menu Items (Prices in BDT)
INSERT INTO menu_items (name, description, price, category, is_featured, tags) VALUES
('Single Origin Espresso', 'ডার্ক চকলেট এবং ক্যারামেলের নোট সহ আমাদের স্বাক্ষর এসপ্রেসো মিশ্রণ।', 120.00, 'coffee', TRUE, '["espresso", "strong", "hot"]'),
('Traditional Cappuccino', 'এসপ্রেসো, স্টিমড মিল্ক এবং ভেলভেটি মাইক্রোফোম সমান অংশ।', 180.00, 'coffee', TRUE, '["espresso", "classic", "hot"]'),
('Café Latte', 'স্টিমড দুধ সহ মসৃণ এসপ্রেসো এবং ফোমের একটি হালকা স্তর।', 190.00, 'coffee', FALSE, '["latte", "smooth", "hot"]'),
('Iced Coffee', 'বরফ সহ সতেজ ঠান্ডা কফি। ঢাকার উষ্ণ আবহাওয়ার জন্য নিখুঁত।', 150.00, 'coffee', FALSE, '["cold", "refreshing", "iced"]'),
('বাংলাদেশ ব্লেন্ড', 'বান্দরবান পাহাড় থেকে স্থানীয়ভাবে প্রাপ্ত কফি বিন ব্যবহার করে বিশেষ মিশ্রণ।', 160.00, 'coffee', TRUE, '["local", "special", "hot"]'),
('চা (ঐতিহ্যবাহী চা)', 'ক্লাসিক বাংলাদেশী দুধ চা। দেশী চায়ের আসল স্বাদ।', 50.00, 'tea', TRUE, '["bangladeshi", "milk tea", "hot"]'),
('লেবু চা', 'তাজা লেবু সহ সতেজ কালো চা।', 60.00, 'tea', FALSE, '["lemon", "refreshing", "hot"]'),
('গ্রিন টি', 'স্বাস্থ্যকর এবং হালকা সবুজ চা।', 80.00, 'tea', FALSE, '["green tea", "healthy", "hot"]'),
('মসলা চাই', 'এলাচ, দারচিনি এবং আদা দিয়ে মশলাদার চা।', 90.00, 'tea', FALSE, '["spiced", "masala", "hot"]'),
('সিঙ্গারা (সমোসা)', 'মসলাযুক্ত আলু এবং মটর দিয়ে ভরা খাস্তা ভাজা পেস্ট্রি।', 30.00, 'food', TRUE, '["bangladeshi", "fried", "vegetarian"]'),
('পিঠা সংগ্রহ', 'ঐতিহ্যবাহী বাংলাদেশী চালের পিঠা - ভাপা পিঠা, চিতই পিঠা। শীতকালীন বিশেষ! ', 120.00, 'dessert', TRUE, '["bangladeshi", "traditional", "sweet"]'),
('ঝালমুড়ি', 'সরিষার তেল, কাঁচা মরিচ, পেঁয়াজ এবং ধনে পাতা সহ মশলাদার মুড়ি মিশ্রণ।', 50.00, 'food', FALSE, '["bangladeshi", "spicy", "street food"]'),
('সিঙ্গারা-চা কম্বো', 'পারফেক্ট কম্বো - ২টি সিঙ্গারা এবং এক কাপ ঐতিহ্যবাহী চা।', 100.00, 'food', TRUE, '["combo", "bangladeshi", "popular"]'),
('Butter Croissant', '২৭ স্তর মাখন এবং আটা সহ ঐতিহ্যবাহী ফরাসি croissant।', 150.00, 'pastry', TRUE, '["pastry", "french", "buttery"]'),
('Chocolate Brownie', 'রিচ, ফাজি চকলেট ব্রাউনি। পড়ার সময় নিখুঁত মিষ্টি ট্রিট।', 120.00, 'dessert', FALSE, '["chocolate", "sweet", "brownie"]'),
('Banana Bread Slice', 'ঘরে তৈরি আর্দ্র কলা রুটি। স্বাস্থ্যকর এবং সুস্বাদু।', 100.00, 'pastry', FALSE, '["banana", "bread", "homemade"]'),
('Chicken Sandwich', 'তাজা শাকসবজি এবং আমাদের বিশেষ সস সহ গ্রিলড চিকেন স্যান্ডউইচ।', 250.00, 'food', FALSE, '["sandwich", "chicken", "filling"]'),
('Vegetable Sandwich', 'পনির এবং ভেষজ সহ তাজা উদ্ভিজ্জ স্যান্ডউইচ।', 180.00, 'food', FALSE, '["sandwich", "vegetarian", "healthy"]'),
('Pasta Alfredo', 'আলফ্রেডো সস, মাশরুম এবং ভেষজ সহ ক্রিমি পাস্তা।', 350.00, 'food', FALSE, '["pasta", "italian", "creamy"]'),
('Club Sandwich', 'চিকেন, ডিম, শাকসবজি এবং মেয়ো সহ ট্রিপল-ডেকার স্যান্ডউইচ।', 320.00, 'food', FALSE, '["sandwich", "filling", "complete meal"]');

-- Insert sample contact messages
INSERT INTO contact_messages (name, email, subject, message, phone) VALUES
('রহিম আহমেদ', 'rahim@example.com', 'বই খোঁজা', 'আপনার কাছে কি হুমায়ূন আহমেদের সম্পূর্ণ সংগ্রহ আছে? আমি সব বই কিনতে চাই।', '01712345678'),
('সারাহ খান', 'sarah@example.com', 'ইভেন্ট নিবন্ধন', 'বাংলা সাহিত্য আড্ডা ইভেন্টের জন্য আমি কীভাবে নিবন্ধন করতে পারি? ', '01812345678'),
('কামাল হোসেন', 'kamal@example.com', 'সদস্যপদ', 'Aesthete Book Cafe এ সদস্যপদের সুবিধা কী?', '01912345678');

-- Insert sample user settings for admin
INSERT INTO user_settings (user_id, email_notifications, privacy_settings) 
VALUES (1, '{"events": true, "news": true, "messages": true}', '{"show_profile": true, "show_events": true}');