<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

require_once '../../includes/config.php';
require_once '../../includes/db.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit;
}

// Get POST data
$data = json_decode(file_get_contents('php://input'), true);

// Validate required fields
if (!$data || empty($data['username']) || empty($data['email']) || empty($data['password'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Username, email, and password are required']);
    exit;
}

// Validate email format
if (!filter_var($data['email'], FILTER_VALIDATE_EMAIL)) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Invalid email format']);
    exit;
}

// Validate password length
if (strlen($data['password']) < 6) {
    http_response_code(400);
    echo json_encode(['success' => false, 'message' => 'Password must be at least 6 characters']);
    exit;
}

$db = Database::getInstance();
$conn = $db->getConnection();

// Check if email already exists
$stmt = $conn->prepare("SELECT id FROM users WHERE email = ? ");
$stmt->bind_param("s", $data['email']);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    echo json_encode(['success' => false, 'message' => 'Email already registered']);
    $stmt->close();
    $conn->close();
    exit;
}
$stmt->close();

// Check if username already exists
$stmt = $conn->prepare("SELECT id FROM users WHERE username = ?");
$stmt->bind_param("s", $data['username']);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    echo json_encode(['success' => false, 'message' => 'Username already taken']);
    $stmt->close();
    $conn->close();
    exit;
}
$stmt->close();

// Hash password
$hashedPassword = password_hash($data['password'], PASSWORD_DEFAULT);

// Generate verification token
$verificationToken = bin2hex(random_bytes(32));

// Insert user
$stmt = $conn->prepare("INSERT INTO users (username, email, password, full_name, phone, verification_token, is_verified, is_admin) VALUES (?, ?, ?, ?, ?, ?, TRUE, FALSE)");
$fullName = isset($data['fullName']) ? $data['fullName'] : '';
$phone = isset($data['phone']) ? $data['phone'] : '';

$stmt->bind_param("ssssss", 
    $data['username'], 
    $data['email'], 
    $hashedPassword, 
    $fullName, 
    $phone, 
    $verificationToken
);

if ($stmt->execute()) {
    echo json_encode([
        'success' => true,
        'message' => 'Registration successful!  You can now login.',
        'user_id' => $stmt->insert_id
    ]);
} else {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Registration failed.  Please try again.']);
}

$stmt->close();
$conn->close();
?>