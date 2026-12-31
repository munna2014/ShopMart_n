<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Product;
use App\Models\ProductImage;
use Illuminate\Database\Seeder;

class ProductSeeder extends Seeder
{
    public function run(): void
    {
        $path = database_path('seeders/data/products.json');
        if (!is_file($path)) {
            $this->command?->error("Product manifest not found at {$path}");
            return;
        }

        $items = json_decode((string) file_get_contents($path), true);
        if (!is_array($items)) {
            $this->command?->error('Invalid JSON in products.json');
            return;
        }

        $categories = Category::all()->keyBy('slug');
        $baseUrl = rtrim((string) config('app.url', 'http://localhost:8001'), '/');
        $count = 0;

        foreach ($items as $item) {
            $slug = $item['category_slug'] ?? '';
            $category = $categories->get($slug);
            if (!$category) {
                $this->command?->warn("Skipping {$item['sku']}: category '{$slug}' not found.");
                continue;
            }

            $imageUrl = "{$baseUrl}/storage/products/{$item['image_file']}";
            $discountPercent = $item['discount_percent'] ?? null;

            $product = Product::updateOrCreate(
                ['sku' => $item['sku']],
                [
                    'name' => $item['name'],
                    'description' => $item['description'],
                    'price' => $item['price'],
                    'currency' => $item['currency'] ?? 'USD',
                    'stock_quantity' => $item['stock_quantity'] ?? 25,
                    'image_url' => $imageUrl,
                    'is_active' => true,
                    'category_id' => $category->id,
                    'color' => $item['color'] ?? null,
                    'material' => $item['material'] ?? null,
                    'brand' => $item['brand'] ?? null,
                    'size' => $item['size'] ?? null,
                    'weight' => $item['weight'] ?? null,
                    'dimensions' => $item['dimensions'] ?? null,
                    'highlight_1' => $item['highlight_1'] ?? null,
                    'highlight_2' => $item['highlight_2'] ?? null,
                    'highlight_3' => $item['highlight_3'] ?? null,
                    'highlight_4' => $item['highlight_4'] ?? null,
                    'discount_percent' => $discountPercent,
                    'discount_starts_at' => $discountPercent ? now()->subDay() : null,
                    'discount_ends_at' => $discountPercent ? now()->addDays(30) : null,
                ]
            );

            ProductImage::where('product_id', $product->id)->delete();

            ProductImage::create([
                'product_id' => $product->id,
                'url' => $imageUrl,
                'alt_text' => $item['name'],
                'is_primary' => true,
            ]);

            foreach ($item['gallery_urls'] ?? [] as $gUrl) {
                ProductImage::create([
                    'product_id' => $product->id,
                    'url' => $gUrl,
                    'alt_text' => $item['name'],
                    'is_primary' => false,
                ]);
            }

            $count++;
        }

        $this->command?->info("Seeded {$count} products with real photos and descriptions.");
    }
}
