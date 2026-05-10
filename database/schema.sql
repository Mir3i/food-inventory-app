-- database/schema.sql

-- ============================================
-- USERS TABLE (extends Supabase auth.users)
-- ============================================
CREATE TABLE public.users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email VARCHAR(255) UNIQUE NOT NULL,
  full_name VARCHAR(255),
  avatar_url TEXT,
  
  -- Weight tracking
  current_weight DECIMAL(5, 2),
  target_weight DECIMAL(5, 2),
  weight_unit VARCHAR(2) DEFAULT 'kg', -- kg or lb
  
  -- Nutrition goals
  daily_calories_target INTEGER,
  daily_protein_target INTEGER,
  daily_carbs_target INTEGER,
  daily_fat_target INTEGER,
  
  -- Preferences
  weight_gain_mode BOOLEAN DEFAULT false,
  theme VARCHAR(10) DEFAULT 'dark',
  notifications_enabled BOOLEAN DEFAULT true,
  
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- PRODUCT CATEGORIES
-- ============================================
CREATE TABLE public.product_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE,
  name VARCHAR(100) NOT NULL,
  icon VARCHAR(50), -- Lucide icon name
  color VARCHAR(7), -- Hex color
  is_system BOOLEAN DEFAULT false, -- System vs custom category
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- PRODUCTS (INVENTORY)
-- ============================================
CREATE TABLE public.products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  category_id UUID REFERENCES public.product_categories(id) ON DELETE SET NULL,
  
  -- Basic info
  name VARCHAR(255) NOT NULL,
  description TEXT,
  brand VARCHAR(100),
  barcode VARCHAR(50),
  
  -- Quantity
  quantity DECIMAL(10, 2) NOT NULL DEFAULT 0,
  unit VARCHAR(20) NOT NULL, -- g, kg, ml, l, pieces, etc
  initial_quantity DECIMAL(10, 2), -- For usage tracking
  
  -- Pricing
  price DECIMAL(10, 2),
  currency VARCHAR(3) DEFAULT 'USD',
  
  -- Nutrition (per 100g/100ml)
  calories DECIMAL(8, 2),
  protein DECIMAL(8, 2),
  carbs DECIMAL(8, 2),
  fat DECIMAL(8, 2),
  fiber DECIMAL(8, 2),
  sugar DECIMAL(8, 2),
  sodium DECIMAL(8, 2),
  
  -- Dates
  purchase_date DATE,
  expiration_date DATE,
  
  -- Storage
  location VARCHAR(100), -- Fridge, Freezer, Pantry
  
  -- Image
  image_url TEXT,
  image_public_id VARCHAR(255), -- For Supabase storage
  
  -- Status
  is_available BOOLEAN DEFAULT true,
  low_stock_threshold DECIMAL(10, 2) DEFAULT 10,
  notes TEXT,
  
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- MEALS
-- ============================================
CREATE TABLE public.meals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  
  name VARCHAR(255) NOT NULL,
  description TEXT,
  recipe TEXT,
  meal_type VARCHAR(20) NOT NULL, -- breakfast, lunch, dinner, snack
  meal_date DATE NOT NULL,
  meal_time TIME,
  
  -- Nutrition (calculated from items)
  total_calories DECIMAL(10, 2) DEFAULT 0,
  total_protein DECIMAL(10, 2) DEFAULT 0,
  total_carbs DECIMAL(10, 2) DEFAULT 0,
  total_fat DECIMAL(10, 2) DEFAULT 0,
  
  -- Status
  is_completed BOOLEAN DEFAULT false,
  completed_at TIMESTAMPTZ,
  
  -- Image
  image_url TEXT,
  
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- MEAL ITEMS (Products in meals)
-- ============================================
CREATE TABLE public.meal_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  meal_id UUID NOT NULL REFERENCES public.meals(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE RESTRICT,
  
  quantity_used DECIMAL(10, 2) NOT NULL,
  unit VARCHAR(20),
  
  -- Nutrition for this portion
  calories DECIMAL(10, 2),
  protein DECIMAL(10, 2),
  carbs DECIMAL(10, 2),
  fat DECIMAL(10, 2),
  
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- INVENTORY LOGS (Audit trail)
-- ============================================
CREATE TABLE public.inventory_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE CASCADE,
  meal_id UUID REFERENCES public.meals(id) ON DELETE SET NULL,
  
  action VARCHAR(20) NOT NULL, -- added, used, removed, expired, edited
  quantity_change DECIMAL(10, 2),
  quantity_before DECIMAL(10, 2),
  quantity_after DECIMAL(10, 2),
  reason TEXT,
  
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- WEIGHT LOGS
-- ============================================
CREATE TABLE public.weight_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  
  weight DECIMAL(5, 2) NOT NULL,
  weight_unit VARCHAR(2) DEFAULT 'kg',
  notes TEXT,
  recorded_date DATE NOT NULL,
  
  created_at TIMESTAMPTZ DEFAULT NOW(),
  
  UNIQUE(user_id, recorded_date)
);

-- ============================================
-- NUTRITION TARGETS (Daily goals)
-- ============================================
CREATE TABLE public.nutrition_targets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  
  target_date DATE NOT NULL,
  calories_target INTEGER,
  protein_target INTEGER,
  carbs_target INTEGER,
  fat_target INTEGER,
  
  created_at TIMESTAMPTZ DEFAULT NOW(),
  
  UNIQUE(user_id, target_date)
);

-- ============================================
-- NOTIFICATIONS
-- ============================================
CREATE TABLE public.notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  
  type VARCHAR(50) NOT NULL, -- expiry_warning, low_stock, meal_reminder
  title VARCHAR(255) NOT NULL,
  message TEXT,
  
  product_id UUID REFERENCES public.products(id) ON DELETE CASCADE,
  meal_id UUID REFERENCES public.meals(id) ON DELETE CASCADE,
  
  is_read BOOLEAN DEFAULT false,
  read_at TIMESTAMPTZ,
  
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- INDEXES FOR PERFORMANCE
-- ============================================
CREATE INDEX idx_products_user_id ON public.products(user_id);
CREATE INDEX idx_products_category_id ON public.products(category_id);
CREATE INDEX idx_products_expiration ON public.products(expiration_date) WHERE expiration_date IS NOT NULL;
CREATE INDEX idx_products_quantity ON public.products(quantity) WHERE is_available = true;

CREATE INDEX idx_meals_user_date ON public.meals(user_id, meal_date);
CREATE INDEX idx_meals_type ON public.meals(meal_type);

CREATE INDEX idx_meal_items_meal_id ON public.meal_items(meal_id);
CREATE INDEX idx_meal_items_product_id ON public.meal_items(product_id);

CREATE INDEX idx_inventory_logs_user_id ON public.inventory_logs(user_id);
CREATE INDEX idx_inventory_logs_product_id ON public.inventory_logs(product_id);
CREATE INDEX idx_inventory_logs_created_at ON public.inventory_logs(created_at DESC);

CREATE INDEX idx_weight_logs_user_date ON public.weight_logs(user_id, recorded_date DESC);

CREATE INDEX idx_notifications_user_unread ON public.notifications(user_id, is_read) WHERE is_read = false;

-- ============================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.meal_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inventory_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.weight_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.nutrition_targets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.notifications ENABLE ROW LEVEL SECURITY;

-- Users policies
CREATE POLICY "Users can view own profile" ON public.users
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" ON public.users
  FOR UPDATE USING (auth.uid() = id);

-- Products policies
CREATE POLICY "Users can view own products" ON public.products
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own products" ON public.products
  FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update own products" ON public.products
  FOR UPDATE USING (auth.uid() = user_id);

CREATE POLICY "Users can delete own products" ON public.products
  FOR DELETE USING (auth.uid() = user_id);

-- Similar policies for other tables...
CREATE POLICY "Users can manage own categories" ON public.product_categories
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own meals" ON public.meals
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage meal items" ON public.meal_items
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.meals WHERE id = meal_id AND user_id = auth.uid())
  );

CREATE POLICY "Users can view own logs" ON public.inventory_logs
  FOR SELECT USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own weight logs" ON public.weight_logs
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own targets" ON public.nutrition_targets
  FOR ALL USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own notifications" ON public.notifications
  FOR ALL USING (auth.uid() = user_id);

-- ============================================
-- FUNCTIONS & TRIGGERS
-- ============================================

-- Update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON public.users
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_products_updated_at
  BEFORE UPDATE ON public.products
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_meals_updated_at
  BEFORE UPDATE ON public.meals
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Calculate meal nutrition
CREATE OR REPLACE FUNCTION calculate_meal_nutrition()
RETURNS TRIGGER AS $$
BEGIN
  UPDATE public.meals
  SET
    total_calories = (SELECT COALESCE(SUM(calories), 0) FROM public.meal_items WHERE meal_id = NEW.meal_id),
    total_protein = (SELECT COALESCE(SUM(protein), 0) FROM public.meal_items WHERE meal_id = NEW.meal_id),
    total_carbs = (SELECT COALESCE(SUM(carbs), 0) FROM public.meal_items WHERE meal_id = NEW.meal_id),
    total_fat = (SELECT COALESCE(SUM(fat), 0) FROM public.meal_items WHERE meal_id = NEW.meal_id)
  WHERE id = NEW.meal_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_meal_nutrition
  AFTER INSERT OR UPDATE OR DELETE ON public.meal_items
  FOR EACH ROW EXECUTE FUNCTION calculate_meal_nutrition();

-- Log inventory changes
CREATE OR REPLACE FUNCTION log_inventory_change()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'UPDATE' AND OLD.quantity != NEW.quantity THEN
    INSERT INTO public.inventory_logs (user_id, product_id, action, quantity_change, quantity_before, quantity_after)
    VALUES (NEW.user_id, NEW.id, 'edited', NEW.quantity - OLD.quantity, OLD.quantity, NEW.quantity);
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER log_product_quantity_change
  AFTER UPDATE ON public.products
  FOR EACH ROW EXECUTE FUNCTION log_inventory_change();

-- ============================================
-- SEED SYSTEM CATEGORIES
-- ============================================
INSERT INTO public.product_categories (name, icon, color, is_system) VALUES
  ('Rice & Grains', 'Wheat', '#F59E0B', true),
  ('Pasta', 'Utensils', '#EF4444', true),
  ('Dairy', 'Milk', '#3B82F6', true),
  ('Meat', 'Beef', '#DC2626', true),
  ('Chicken', 'Drumstick', '#F97316', true),
  ('Fish', 'Fish', '#06B6D4', true),
  ('Vegetables', 'Carrot', '#10B981', true),
  ('Fruits', 'Apple', '#EC4899', true),
  ('Oils', 'Droplet', '#FBBF24', true),
  ('Snacks', 'Cookie', '#A855F7', true),
  ('Supplements', 'Pill', '#8B5CF6', true),
  ('Drinks', 'Coffee', '#6366F1', true);