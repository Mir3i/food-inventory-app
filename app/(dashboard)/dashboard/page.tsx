// app/(dashboard)/dashboard/page.tsx

import { createServerClient } from '@/lib/supabase/server';
import { redirect } from 'next/navigation';
import { StatsGrid } from '@/components/dashboard/StatsGrid';
import { ExpiryWarnings } from '@/components/dashboard/ExpiryWarnings';
import { NutritionSummary } from '@/components/dashboard/NutritionSummary';
import { ActivityChart } from '@/components/dashboard/ActivityChart';
import { QuickActions } from '@/components/dashboard/QuickActions';

export default async function DashboardPage() {
  const supabase = createServerClient();

  const {
    data: { session },
  } = await supabase.auth.getSession();

  if (!session) {
    redirect('/login');
  }

  // Fetch dashboard data
  const [productsData, mealsData, weightData] = await Promise.all([
    supabase
      .from('products')
      .select('*')
      .eq('user_id', session.user.id)
      .eq('is_available', true),
    supabase
      .from('meals')
      .select('*')
      .eq('user_id', session.user.id)
      .gte('meal_date', new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString()),
    supabase
      .from('weight_logs')
      .select('*')
      .eq('user_id', session.user.id)
      .order('recorded_date', { ascending: false })
      .limit(30),
  ]);

  const products = productsData.data || [];
  const meals = mealsData.data || [];
  const weightLogs = weightData.data || [];

  return (
    <div className="min-h-screen bg-gradient-to-br from-[#0A0E27] via-[#131829] to-[#1A1F3A] p-6">
      {/* Header */}
      <div className="mb-8">
        <h1 className="mb-2 bg-gradient-to-r from-[#00D4FF] via-[#6366F1] to-[#8B5CF6] bg-clip-text text-5xl font-black tracking-tight text-transparent">
          Dashboard
        </h1>
        <p className="text-gray-400">Welcome back! Here's your overview.</p>
      </div>

      {/* Quick Actions */}
      <QuickActions />

      {/* Stats Grid */}
      <StatsGrid products={products} meals={meals} weightLogs={weightLogs} />

      {/* Charts & Info */}
      <div className="mt-8 grid grid-cols-1 gap-6 lg:grid-cols-3">
        <div className="lg:col-span-2">
          <ActivityChart meals={meals} />
        </div>
        <div>
          <NutritionSummary meals={meals} />
        </div>
      </div>

      {/* Expiry Warnings */}
      <ExpiryWarnings products={products} />
    </div>
  );
}