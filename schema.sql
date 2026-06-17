-- Enable UUID extension if not enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Users Table (can map to Supabase auth.users or act as custom profiles)
CREATE TABLE IF NOT EXISTS public.users (
    id UUID PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    role VARCHAR(50) DEFAULT 'customer' CHECK (role IN ('admin', 'receptionist', 'customer')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Rooms Table
CREATE TABLE IF NOT EXISTS public.rooms (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    room_number VARCHAR(50) UNIQUE NOT NULL,
    room_type VARCHAR(100) NOT NULL,
    price NUMERIC(10, 2) NOT NULL,
    capacity INTEGER NOT NULL,
    status VARCHAR(50) DEFAULT 'Available' CHECK (status IN ('Available', 'Booked', 'Occupied', 'Maintenance')),
    image_url TEXT,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Bookings Table
CREATE TABLE IF NOT EXISTS public.bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
    room_id UUID REFERENCES public.rooms(id) ON DELETE CASCADE,
    check_in DATE NOT NULL,
    check_out DATE NOT NULL,
    status VARCHAR(50) DEFAULT 'Confirmed' CHECK (status IN ('Pending', 'Confirmed', 'CheckedIn', 'CheckedOut', 'Cancelled')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Payments Table
CREATE TABLE IF NOT EXISTS public.payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID REFERENCES public.bookings(id) ON DELETE CASCADE,
    amount NUMERIC(10, 2) NOT NULL,
    payment_method VARCHAR(100) NOT NULL CHECK (payment_method IN ('UPI', 'Credit Card', 'Debit Card', 'Net Banking')),
    payment_status VARCHAR(50) DEFAULT 'Paid' CHECK (payment_status IN ('Pending', 'Paid', 'Refunded')),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 5. Staff Table
CREATE TABLE IF NOT EXISTS public.staff (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(255) NOT NULL,
    role VARCHAR(100) NOT NULL CHECK (role IN ('Manager', 'Receptionist', 'Housekeeping', 'Accountant')),
    salary NUMERIC(10, 2) NOT NULL,
    phone VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Seed Data (Optional, but gives a starting state)
-- Insert initial rooms
INSERT INTO public.rooms (room_number, room_type, price, capacity, status, image_url, description)
VALUES 
('101', 'Deluxe Room', 120.00, 2, 'Available', '/images/room-deluxe.png', 'A premium cozy room with a king-sized bed, high-speed Wi-Fi, and a stunning city view.'),
('102', 'Deluxe Room', 120.00, 2, 'Available', '/images/room-deluxe.png', 'Spacious deluxe room featuring modern amenities, private balcony, and flat-screen TV.'),
('201', 'Executive Suite', 250.00, 4, 'Available', '/images/room-executive.png', 'Luxurious two-room suite with office space, mini-bar, luxury bath, and panoramic view.'),
('202', 'Executive Suite', 250.00, 4, 'Available', '/images/room-executive.png', 'Perfect for business travelers, includes a workspace, free lounge access, and plush bedding.'),
('301', 'Penthouse Suite', 550.00, 6, 'Available', '/images/room-penthouse.png', 'Our ultimate luxury suite featuring a private jacuzzi, full kitchen, personal butler service, and private terrace.');

-- Insert initial staff
INSERT INTO public.staff (name, role, salary, phone)
VALUES 
('John Doe', 'Manager', 5500.00, '+1 (555) 019-2834'),
('Sarah Jenkins', 'Receptionist', 3200.00, '+1 (555) 014-9821'),
('Michael Chang', 'Housekeeping', 2400.00, '+1 (555) 012-3456'),
('Emily Watson', 'Accountant', 4200.00, '+1 (555) 018-7654');
