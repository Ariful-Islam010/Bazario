-- ====================================================================
-- STEP 1: DROP ALL EXISTING POLICIES
-- Run this first, then run STEP 2
-- ====================================================================

-- addresses
DROP POLICY IF EXISTS "Users can manage their own addresses" ON public.addresses;

-- audit_logs
DROP POLICY IF EXISTS "Admins can view all audit logs" ON public.audit_logs;
DROP POLICY IF EXISTS "Authenticated users can insert audit logs" ON public.audit_logs;

-- banners
DROP POLICY IF EXISTS "Active banners are viewable by everyone" ON public.banners;
DROP POLICY IF EXISTS "Admins can manage banners" ON public.banners;

-- cart_items
DROP POLICY IF EXISTS "Users can manage their own cart items" ON public.cart_items;

-- categories
DROP POLICY IF EXISTS "Admins can insert/update/delete categories" ON public.categories;
DROP POLICY IF EXISTS "Admins can manage categories" ON public.categories;
DROP POLICY IF EXISTS "Categories are viewable by everyone" ON public.categories;

-- conversations
DROP POLICY IF EXISTS "Users view own conversations" ON public.conversations;
DROP POLICY IF EXISTS "Participants can insert conversations" ON public.conversations;
DROP POLICY IF EXISTS "Participants can update conversations" ON public.conversations;
DROP POLICY IF EXISTS "Users insert conversations" ON public.conversations;
DROP POLICY IF EXISTS "Participants can view conversations" ON public.conversations;

-- messages
DROP POLICY IF EXISTS "Conversation participants can view messages" ON public.messages;
DROP POLICY IF EXISTS "Users send messages" ON public.messages;
DROP POLICY IF EXISTS "Users view messages" ON public.messages;
DROP POLICY IF EXISTS "Conversation participants can insert messages" ON public.messages;

-- order_items
DROP POLICY IF EXISTS "Users can insert order items when creating order" ON public.order_items;
DROP POLICY IF EXISTS "Users can insert their order items" ON public.order_items;
DROP POLICY IF EXISTS "Users can view order items" ON public.order_items;
DROP POLICY IF EXISTS "Users can view their own order items" ON public.order_items;
DROP POLICY IF EXISTS "Sellers can update item status of their items" ON public.order_items;
DROP POLICY IF EXISTS "Sellers, Admins, and Order owners can update item status" ON public.order_items;
DROP POLICY IF EXISTS "Users can view own order items" ON public.order_items;
DROP POLICY IF EXISTS "Users can insert order items" ON public.order_items;

-- orders
DROP POLICY IF EXISTS "Users can view their own orders" ON public.orders;
DROP POLICY IF EXISTS "Users can create orders" ON public.orders;
DROP POLICY IF EXISTS "Users can view own orders" ON public.orders;
DROP POLICY IF EXISTS "Users can insert own orders" ON public.orders;
DROP POLICY IF EXISTS "Users can insert their own orders" ON public.orders;
DROP POLICY IF EXISTS "Admins can update orders" ON public.orders;
DROP POLICY IF EXISTS "Users can cancel their own pending orders" ON public.orders;

-- products
DROP POLICY IF EXISTS "Sellers can insert their own products" ON public.products;
DROP POLICY IF EXISTS "Sellers can delete their own products" ON public.products;
DROP POLICY IF EXISTS "Active products are viewable by everyone" ON public.products;
DROP POLICY IF EXISTS "Sellers can update their own products" ON public.products;

-- profiles
DROP POLICY IF EXISTS "Users can insert their own profile." ON public.profiles;
DROP POLICY IF EXISTS "Users can insert their own profile" ON public.profiles;
DROP POLICY IF EXISTS "Users can update their own profile." ON public.profiles;
DROP POLICY IF EXISTS "Public profiles are viewable by everyone." ON public.profiles;
DROP POLICY IF EXISTS "Public profiles are viewable by authenticated users" ON public.profiles;
DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;

-- reviews
DROP POLICY IF EXISTS "Authenticated users can post their own reviews" ON public.reviews;
DROP POLICY IF EXISTS "Anyone can view reviews" ON public.reviews;

-- wishlists
DROP POLICY IF EXISTS "Users can manage their own wishlist items" ON public.wishlists;

-- Also drop any new policies from previous failed attempts
DROP POLICY IF EXISTS "profiles_public_read" ON public.profiles;
DROP POLICY IF EXISTS "profiles_insert_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_user_update_own" ON public.profiles;
DROP POLICY IF EXISTS "profiles_admin_all" ON public.profiles;
DROP POLICY IF EXISTS "categories_public_read" ON public.categories;
DROP POLICY IF EXISTS "categories_admin_write" ON public.categories;
DROP POLICY IF EXISTS "banners_public_read" ON public.banners;
DROP POLICY IF EXISTS "banners_admin_all" ON public.banners;
DROP POLICY IF EXISTS "products_public_read" ON public.products;
DROP POLICY IF EXISTS "products_seller_read_own" ON public.products;
DROP POLICY IF EXISTS "products_seller_insert" ON public.products;
DROP POLICY IF EXISTS "products_seller_update" ON public.products;
DROP POLICY IF EXISTS "products_seller_delete" ON public.products;
DROP POLICY IF EXISTS "products_admin_all" ON public.products;
DROP POLICY IF EXISTS "cart_items_user_own" ON public.cart_items;
DROP POLICY IF EXISTS "orders_customer_read" ON public.orders;
DROP POLICY IF EXISTS "orders_customer_insert" ON public.orders;
DROP POLICY IF EXISTS "orders_customer_cancel" ON public.orders;
DROP POLICY IF EXISTS "orders_admin_all" ON public.orders;
DROP POLICY IF EXISTS "order_items_customer_read" ON public.order_items;
DROP POLICY IF EXISTS "order_items_seller_read" ON public.order_items;
DROP POLICY IF EXISTS "order_items_seller_update" ON public.order_items;
DROP POLICY IF EXISTS "order_items_customer_insert" ON public.order_items;
DROP POLICY IF EXISTS "order_items_admin_all" ON public.order_items;
DROP POLICY IF EXISTS "addresses_user_own" ON public.addresses;
DROP POLICY IF EXISTS "addresses_admin_read" ON public.addresses;
DROP POLICY IF EXISTS "conversations_participant_read" ON public.conversations;
DROP POLICY IF EXISTS "conversations_insert" ON public.conversations;
DROP POLICY IF EXISTS "conversations_participant_update" ON public.conversations;
DROP POLICY IF EXISTS "conversations_admin_all" ON public.conversations;
DROP POLICY IF EXISTS "messages_participant_read" ON public.messages;
DROP POLICY IF EXISTS "messages_participant_insert" ON public.messages;
DROP POLICY IF EXISTS "messages_admin_read" ON public.messages;
DROP POLICY IF EXISTS "reviews_public_read" ON public.reviews;
DROP POLICY IF EXISTS "reviews_user_insert" ON public.reviews;
DROP POLICY IF EXISTS "reviews_user_update" ON public.reviews;
DROP POLICY IF EXISTS "reviews_user_delete" ON public.reviews;
DROP POLICY IF EXISTS "reviews_admin_all" ON public.reviews;
DROP POLICY IF EXISTS "wishlists_user_own" ON public.wishlists;
DROP POLICY IF EXISTS "audit_logs_admin_read" ON public.audit_logs;
DROP POLICY IF EXISTS "audit_logs_insert" ON public.audit_logs;
DROP POLICY IF EXISTS "banners_public_read_active" ON public.banners;
DROP POLICY IF EXISTS "products_public_read_active" ON public.products;
DROP POLICY IF EXISTS "products_verified_seller_insert" ON public.products;
DROP POLICY IF EXISTS "products_seller_update_own" ON public.products;
DROP POLICY IF EXISTS "products_seller_delete_own" ON public.products;
DROP POLICY IF EXISTS "orders_customer_read_own" ON public.orders;
DROP POLICY IF EXISTS "orders_customer_insert_own" ON public.orders;
DROP POLICY IF EXISTS "orders_customer_cancel_own" ON public.orders;
DROP POLICY IF EXISTS "order_items_customer_read_own" ON public.order_items;
DROP POLICY IF EXISTS "order_items_seller_read_own" ON public.order_items;
DROP POLICY IF EXISTS "order_items_seller_update_status" ON public.order_items;
DROP POLICY IF EXISTS "order_items_customer_insert" ON public.order_items;
DROP POLICY IF EXISTS "conversations_authenticated_insert" ON public.conversations;
DROP POLICY IF EXISTS "conversations_participant_update" ON public.conversations;
DROP POLICY IF EXISTS "wishlists_user_own" ON public.wishlists;
DROP POLICY IF EXISTS "audit_logs_authenticated_insert" ON public.audit_logs;


-- ====================================================================
-- STEP 2: CREATE HELPER FUNCTIONS
-- ====================================================================

CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS
$$
  SELECT COALESCE(
    (SELECT role = 'admin' FROM public.profiles WHERE id = auth.uid()),
    false
  );
$$;

CREATE OR REPLACE FUNCTION public.is_verified_seller()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS
$$
  SELECT COALESCE(
    (SELECT (role = 'seller' AND is_verified_seller = true)
     FROM public.profiles WHERE id = auth.uid()),
    false
  );
$$;


-- ====================================================================
-- STEP 3: CREATE CORRECT POLICIES
-- ====================================================================

-- ── profiles ──
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "profiles_public_read"
ON public.profiles FOR SELECT TO public
USING (true);

CREATE POLICY "profiles_insert_own"
ON public.profiles FOR INSERT TO authenticated
WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_user_update_own"
ON public.profiles FOR UPDATE TO authenticated
USING (auth.uid() = id)
WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_admin_all"
ON public.profiles FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── categories ──
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

CREATE POLICY "categories_public_read"
ON public.categories FOR SELECT TO public
USING (true);

CREATE POLICY "categories_admin_write"
ON public.categories FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── banners ──
ALTER TABLE public.banners ENABLE ROW LEVEL SECURITY;

CREATE POLICY "banners_public_read"
ON public.banners FOR SELECT TO public
USING (is_active = true);

CREATE POLICY "banners_admin_all"
ON public.banners FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── products ──
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

CREATE POLICY "products_public_read"
ON public.products FOR SELECT TO public
USING (is_active = true);

CREATE POLICY "products_seller_read_own"
ON public.products FOR SELECT TO authenticated
USING (seller_id = auth.uid());

CREATE POLICY "products_seller_insert"
ON public.products FOR INSERT TO authenticated
WITH CHECK (seller_id = auth.uid() AND public.is_verified_seller());

CREATE POLICY "products_seller_update"
ON public.products FOR UPDATE TO authenticated
USING (seller_id = auth.uid() AND public.is_verified_seller())
WITH CHECK (seller_id = auth.uid());

CREATE POLICY "products_seller_delete"
ON public.products FOR DELETE TO authenticated
USING (seller_id = auth.uid() AND public.is_verified_seller());

CREATE POLICY "products_admin_all"
ON public.products FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── cart_items ──
ALTER TABLE public.cart_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "cart_items_user_own"
ON public.cart_items FOR ALL TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- ── orders ──
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "orders_customer_read"
ON public.orders FOR SELECT TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "orders_customer_insert"
ON public.orders FOR INSERT TO authenticated
WITH CHECK (user_id = auth.uid());

CREATE POLICY "orders_customer_cancel"
ON public.orders FOR UPDATE TO authenticated
USING (user_id = auth.uid() AND order_status = 'pending')
WITH CHECK (user_id = auth.uid() AND order_status = 'cancelled');

CREATE POLICY "orders_admin_all"
ON public.orders FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── order_items ──
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

CREATE POLICY "order_items_customer_read"
ON public.order_items FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.orders o
    WHERE o.id = order_items.order_id AND o.user_id = auth.uid()
  )
);

CREATE POLICY "order_items_seller_read"
ON public.order_items FOR SELECT TO authenticated
USING (seller_id = auth.uid());

CREATE POLICY "order_items_seller_update"
ON public.order_items FOR UPDATE TO authenticated
USING (seller_id = auth.uid())
WITH CHECK (seller_id = auth.uid());

CREATE POLICY "order_items_customer_insert"
ON public.order_items FOR INSERT TO authenticated
WITH CHECK (
  EXISTS (
    SELECT 1 FROM public.orders o
    WHERE o.id = order_items.order_id AND o.user_id = auth.uid()
  )
);

CREATE POLICY "order_items_admin_all"
ON public.order_items FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── addresses ──
ALTER TABLE public.addresses ENABLE ROW LEVEL SECURITY;

CREATE POLICY "addresses_user_own"
ON public.addresses FOR ALL TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "addresses_admin_read"
ON public.addresses FOR SELECT TO authenticated
USING (public.is_admin());

-- ── conversations ──
ALTER TABLE public.conversations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "conversations_participant_read"
ON public.conversations FOR SELECT TO authenticated
USING (
  buyer_id = auth.uid() OR
  seller_id = auth.uid() OR
  customer_id = auth.uid()
);

CREATE POLICY "conversations_insert"
ON public.conversations FOR INSERT TO authenticated
WITH CHECK (buyer_id = auth.uid() OR customer_id = auth.uid());

CREATE POLICY "conversations_participant_update"
ON public.conversations FOR UPDATE TO authenticated
USING (
  buyer_id = auth.uid() OR
  seller_id = auth.uid() OR
  customer_id = auth.uid()
);

CREATE POLICY "conversations_admin_all"
ON public.conversations FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── messages ──
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

CREATE POLICY "messages_participant_read"
ON public.messages FOR SELECT TO authenticated
USING (
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = messages.conversation_id
    AND (
      c.buyer_id = auth.uid() OR
      c.seller_id = auth.uid() OR
      c.customer_id = auth.uid()
    )
  )
);

CREATE POLICY "messages_participant_insert"
ON public.messages FOR INSERT TO authenticated
WITH CHECK (
  sender_id = auth.uid() AND
  EXISTS (
    SELECT 1 FROM public.conversations c
    WHERE c.id = messages.conversation_id
    AND (
      c.buyer_id = auth.uid() OR
      c.seller_id = auth.uid() OR
      c.customer_id = auth.uid()
    )
  )
);

CREATE POLICY "messages_admin_read"
ON public.messages FOR SELECT TO authenticated
USING (public.is_admin());

-- ── reviews ──
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

CREATE POLICY "reviews_public_read"
ON public.reviews FOR SELECT TO public
USING (true);

CREATE POLICY "reviews_user_insert"
ON public.reviews FOR INSERT TO authenticated
WITH CHECK (user_id = auth.uid());

CREATE POLICY "reviews_user_update"
ON public.reviews FOR UPDATE TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

CREATE POLICY "reviews_user_delete"
ON public.reviews FOR DELETE TO authenticated
USING (user_id = auth.uid());

CREATE POLICY "reviews_admin_all"
ON public.reviews FOR ALL TO authenticated
USING (public.is_admin())
WITH CHECK (public.is_admin());

-- ── wishlists ──
ALTER TABLE public.wishlists ENABLE ROW LEVEL SECURITY;

CREATE POLICY "wishlists_user_own"
ON public.wishlists FOR ALL TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- ── audit_logs ──
ALTER TABLE public.audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "audit_logs_admin_read"
ON public.audit_logs FOR SELECT TO authenticated
USING (public.is_admin());

CREATE POLICY "audit_logs_insert"
ON public.audit_logs FOR INSERT TO authenticated
WITH CHECK (user_id = auth.uid());


-- ====================================================================
-- STEP 4: ROLE ESCALATION PROTECTION TRIGGER
-- ====================================================================
CREATE OR REPLACE FUNCTION public.prevent_role_escalation()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS
$$
DECLARE
  v_role text;
BEGIN
  SELECT role INTO v_role FROM public.profiles WHERE id = auth.uid();
  IF v_role = 'admin' THEN
    RETURN NEW;
  END IF;
  IF NEW.role = 'admin' AND OLD.role <> 'admin' THEN
    RAISE EXCEPTION 'Permission denied: cannot set role to admin';
  END IF;
  IF NEW.is_verified_seller = true AND OLD.is_verified_seller = false THEN
    RAISE EXCEPTION 'Permission denied: only admin can verify sellers';
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS prevent_role_escalation_trigger ON public.profiles;

CREATE TRIGGER prevent_role_escalation_trigger
BEFORE UPDATE ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.prevent_role_escalation();


-- ====================================================================
-- STEP 5: AUTO-CREATE PROFILE ON SIGNUP
-- ====================================================================
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS
$$
BEGIN
  INSERT INTO public.profiles (id, full_name, email, phone, role)
  VALUES (
    NEW.id,
    COALESCE(NEW.raw_user_meta_data->>'full_name', ''),
    COALESCE(NEW.email, ''),
    COALESCE(NEW.raw_user_meta_data->>'phone', ''),
    'customer'
  )
  ON CONFLICT (id) DO NOTHING;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();
