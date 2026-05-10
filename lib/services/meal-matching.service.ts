// lib/services/meal-matching.service.ts

/**
 * Intelligent meal-to-inventory matching
 * NO PAID AI - Pure algorithm
 */

interface IngredientMatch {
  product: Product;
  confidence: number;
  quantityAvailable: number;
}

export class MealMatchingService {
  /**
   * Match meal ingredients to inventory
   */
  static matchIngredients(
    mealIngredients: string[],
    products: Product[]
  ): IngredientMatch[] {
    return mealIngredients
      .map(ingredient => {
        const matches = products
          .filter(p => p.is_available && p.quantity > 0)
          .map(product => ({
            product,
            confidence: this.calculateMatchScore(ingredient, product),
            quantityAvailable: product.quantity,
          }))
          .filter(m => m.confidence > 0.5)
          .sort((a, b) => b.confidence - a.confidence);

        return matches[0];
      })
      .filter(Boolean);
  }

  /**
   * Calculate match score (0-1)
   */
  private static calculateMatchScore(ingredient: string, product: Product): number {
    const ingredientLower = ingredient.toLowerCase();
    const nameLower = product.name.toLowerCase();
    const brandLower = product.brand?.toLowerCase() || '';

    // Exact match
    if (nameLower === ingredientLower) return 1.0;

    // Contains match
    if (nameLower.includes(ingredientLower)) return 0.9;
    if (ingredientLower.includes(nameLower)) return 0.85;

    // Brand match
    if (brandLower.includes(ingredientLower)) return 0.8;

    // Word similarity
    const nameWords = nameLower.split(' ');
    const ingredientWords = ingredientLower.split(' ');
    const commonWords = nameWords.filter(w => ingredientWords.includes(w));
    
    if (commonWords.length > 0) {
      return 0.7 * (commonWords.length / Math.max(nameWords.length, ingredientWords.length));
    }

    return 0;
  }

  /**
   * Calculate if meal can be made
   */
  static canMakeMeal(
    mealIngredients: Array<{ name: string; quantity: number }>,
    products: Product[]
  ): {
    canMake: boolean;
    matches: IngredientMatch[];
    missing: string[];
  } {
    const matches = this.matchIngredients(
      mealIngredients.map(i => i.name),
      products
    );

    const missing = mealIngredients
      .filter(
        ingredient =>
          !matches.some(m => m.product.name.toLowerCase().includes(ingredient.name.toLowerCase()))
      )
      .map(i => i.name);

    return {
      canMake: missing.length === 0,
      matches,
      missing,
    };
  }
}