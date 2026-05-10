// lib/services/meal-suggestions.service.ts

/**
 * Smart meal suggestions WITHOUT paid AI
 * Uses rule-based matching
 */

import { Product } from '@/lib/types/product.types';

interface MealRecipe {
  name: string;
  type: 'breakfast' | 'lunch' | 'dinner' | 'snack';
  requiredIngredients: string[];
  optionalIngredients: string[];
  calories: number;
  protein: number;
  instructions: string;
}

// FREE meal database (can be expanded)
const MEAL_RECIPES: MealRecipe[] = [
  {
    name: 'Chicken Rice Bowl',
    type: 'lunch',
    requiredIngredients: ['chicken', 'rice'],
    optionalIngredients: ['vegetables', 'oil'],
    calories: 450,
    protein: 35,
    instructions: 'Cook rice. Grill chicken. Mix together with vegetables.',
  },
  {
    name: 'Protein Oatmeal',
    type: 'breakfast',
    requiredIngredients: ['oats'],
    optionalIngredients: ['protein powder', 'fruits', 'milk'],
    calories: 350,
    protein: 25,
    instructions: 'Cook oats with milk. Add protein powder and fruits.',
  },
  {
    name: 'Pasta with Chicken',
    type: 'dinner',
    requiredIngredients: ['pasta', 'chicken'],
    optionalIngredients: ['vegetables', 'oil'],
    calories: 550,
    protein: 40,
    instructions: 'Cook pasta. Prepare chicken. Mix with sauce.',
  },
  {
    name: 'Egg Fried Rice',
    type: 'dinner',
    requiredIngredients: ['rice', 'eggs'],
    optionalIngredients: ['vegetables', 'oil'],
    calories: 400,
    protein: 18,
    instructions: 'Fry rice with eggs and vegetables.',
  },
  {
    name: 'Fruit Smoothie',
    type: 'snack',
    requiredIngredients: ['fruits'],
    optionalIngredients: ['milk', 'protein powder'],
    calories: 200,
    protein: 10,
    instructions: 'Blend fruits with milk and protein.',
  },
  // Add more recipes...
];

export class MealSuggestionService {
  /**
   * Suggest meals based on available inventory
   */
  static suggestMeals(products: Product[], mealType?: string): MealRecipe[] {
    const availableIngredients = products
      .filter(p => p.is_available && p.quantity > 0)
      .map(p => p.name.toLowerCase());

    return MEAL_RECIPES
      .filter(recipe => {
        // Filter by meal type if specified
        if (mealType && recipe.type !== mealType) return false;

        // Check if all required ingredients are available
        return recipe.requiredIngredients.every(ingredient =>
          availableIngredients.some(available =>
            available.includes(ingredient) || ingredient.includes(available)
          )
        );
      })
      .sort((a, b) => {
        // Prioritize recipes with more optional ingredients available
        const aOptional = a.optionalIngredients.filter(ing =>
          availableIngredients.some(available => available.includes(ing))
        ).length;
        const bOptional = b.optionalIngredients.filter(ing =>
          availableIngredients.some(available => available.includes(ing))
        ).length;
        return bOptional - aOptional;
      });
  }

  /**
   * Check if a meal can be made with current inventory
   */
  static canMakeMeal(recipe: MealRecipe, products: Product[]): {
    canMake: boolean;
    missingIngredients: string[];
  } {
    const availableIngredients = products
      .filter(p => p.is_available && p.quantity > 0)
      .map(p => p.name.toLowerCase());

    const missing = recipe.requiredIngredients.filter(
      ingredient =>
        !availableIngredients.some(available =>
          available.includes(ingredient) || ingredient.includes(available)
        )
    );

    return {
      canMake: missing.length === 0,
      missingIngredients: missing,
    };
  }

  /**
   * Get meal suggestions for a week
   */
  static generateWeekPlan(products: Product[]): Record<string, MealRecipe[]> {
    const plan: Record<string, MealRecipe[]> = {};
    const types: Array<'breakfast' | 'lunch' | 'dinner'> = ['breakfast', 'lunch', 'dinner'];

    for (let day = 0; day < 7; day++) {
      const date = new Date();
      date.setDate(date.getDate() + day);
      const dateKey = date.toISOString().split('T')[0];

      plan[dateKey] = types.map(type => {
        const suggestions = this.suggestMeals(products, type);
        return suggestions[day % suggestions.length] || suggestions[0];
      }).filter(Boolean);
    }

    return plan;
  }
}