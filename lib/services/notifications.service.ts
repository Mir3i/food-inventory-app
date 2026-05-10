// lib/services/notifications.service.ts

/**
 * Smart notification system
 * Runs locally - NO external services
 */

export class NotificationService {
  /**
   * Check for expiring products
   */
  static async checkExpiringProducts(userId: string) {
    const supabase = createServerClient();

    const sevenDaysFromNow = new Date();
    sevenDaysFromNow.setDate(sevenDaysFromNow.getDate() + 7);

    const { data: expiringProducts } = await supabase
      .from('products')
      .select('*')
      .eq('user_id', userId)
      .eq('is_available', true)
      .lte('expiration_date', sevenDaysFromNow.toISOString())
      .gte('expiration_date', new Date().toISOString());

    if (expiringProducts && expiringProducts.length > 0) {
      // Create notifications
      const notifications = expiringProducts.map(product => ({
        user_id: userId,
        type: 'expiry_warning',
        title: `${product.name} expiring soon`,
        message: `Expires on ${new Date(product.expiration_date!).toLocaleDateString()}`,
        product_id: product.id,
      }));

      await supabase.from('notifications').insert(notifications);
    }
  }

  /**
   * Check for low stock
   */
  static async checkLowStock(userId: string) {
    const supabase = createServerClient();

    const { data: lowStockProducts } = await supabase
      .from('products')
      .select('*')
      .eq('user_id', userId)
      .eq('is_available', true)
      .filter('quantity', 'lte', supabase.rpc('low_stock_threshold'));

    if (lowStockProducts && lowStockProducts.length > 0) {
      const notifications = lowStockProducts.map(product => ({
        user_id: userId,
        type: 'low_stock',
        title: `Low stock: ${product.name}`,
        message: `Only ${product.quantity} ${product.unit} remaining`,
        product_id: product.id,
      }));

      await supabase.from('notifications').insert(notifications);
    }
  }
}