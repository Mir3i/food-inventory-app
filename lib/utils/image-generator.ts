// lib/utils/image-generator.ts

/**
 * Generate beautiful gradient placeholder images
 * NO PAID AI REQUIRED
 */

export function generateProductImage(productName: string, category?: string): string {
  // Color schemes by category
  const colorSchemes = {
    'Rice & Grains': ['#F59E0B', '#FCD34D'],
    'Pasta': ['#EF4444', '#F87171'],
    'Dairy': ['#3B82F6', '#60A5FA'],
    'Meat': ['#DC2626', '#EF4444'],
    'Chicken': ['#F97316', '#FDBA74'],
    'Fish': ['#06B6D4', '#22D3EE'],
    'Vegetables': ['#10B981', '#34D399'],
    'Fruits': ['#EC4899', '#F472B6'],
    'Oils': ['#FBBF24', '#FDE047'],
    'Snacks': ['#A855F7', '#C084FC'],
    'Supplements': ['#8B5CF6', '#A78BFA'],
    'Drinks': ['#6366F1', '#818CF8'],
    default: ['#00D4FF', '#6366F1'],
  };

  const colors = colorSchemes[category as keyof typeof colorSchemes] || colorSchemes.default;
  const initials = productName.substring(0, 2).toUpperCase();

  // Generate SVG
  const svg = `
    <svg width="400" height="400" xmlns="http://www.w3.org/2000/svg">
      <defs>
        <linearGradient id="grad" x1="0%" y1="0%" x2="100%" y2="100%">
          <stop offset="0%" style="stop-color:${colors[0]};stop-opacity:1" />
          <stop offset="100%" style="stop-color:${colors[1]};stop-opacity:1" />
        </linearGradient>
      </defs>
      <rect width="400" height="400" fill="url(#grad)"/>
      <text x="50%" y="50%" text-anchor="middle" dy=".3em" 
            font-family="Arial, sans-serif" font-size="120" 
            font-weight="bold" fill="white" opacity="0.9">
        ${initials}
      </text>
    </svg>
  `;

  // Convert to data URL
  return `data:image/svg+xml;base64,${Buffer.from(svg).toString('base64')}`;
}

/**
 * Alternative: Use DiceBear API (FREE)
 */
export function generateDiceBearImage(productName: string): string {
  const encoded = encodeURIComponent(productName);
  return `https://api.dicebear.com/7.x/shapes/svg?seed=${encoded}&backgroundColor=00D4FF,6366F1`;
}