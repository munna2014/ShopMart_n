<?php

namespace Database\Seeders;

use App\Models\Category;
use App\Models\Product;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;

class ExpandCatalogSeeder extends Seeder
{
    public function run(): void
    {
        $newCategories = [
            [
                'name' => 'Kitchen & Dining',
                'slug' => 'kitchen-dining',
                'description' => 'Cookware, appliances, and modern dining essentials.',
                'icon' => 'M12 6v6m0 0v6m0-6h6m-6 0H6',
                'color' => 'from-amber-500 to-orange-600',
                'is_active' => true,
                'sort_order' => 7,
            ],
            [
                'name' => 'Toys & Games',
                'slug' => 'toys-games',
                'description' => 'Board games, puzzles, and fun toys for all ages.',
                'icon' => 'M14.752 11.168l-3.197-2.132A1 1 0 0010 9.87v4.263a1 1 0 001.555.832l3.197-2.132a1 1 0 000-1.664z',
                'color' => 'from-violet-500 to-purple-600',
                'is_active' => true,
                'sort_order' => 8,
            ],
            [
                'name' => 'Office & Stationery',
                'slug' => 'office-stationery',
                'description' => 'Ergonomic desk gear, notebooks, and productivity tools.',
                'icon' => 'M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z',
                'color' => 'from-slate-600 to-zinc-800',
                'is_active' => true,
                'sort_order' => 9,
            ],
        ];

        foreach ($newCategories as $cat) {
            Category::firstOrCreate(['slug' => $cat['slug']], $cat);
        }

        $catalog = [
            'electronics' => [
                ['Noise-Canceling Earbuds Pro', 129.99, 25, 15, 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?auto=format&fit=crop&w=800&q=80', 'SoundCore'],
                ['Mechanical RGB Keyboard 75%', 94.99, 30, 0, 'https://images.unsplash.com/photo-1511467687858-23d96c32e4ae?auto=format&fit=crop&w=800&q=80', 'KeyForge'],
            ],
            'fashion' => [
                ['Minimalist Leather Crossbody Bag', 79.50, 18, 10, 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?auto=format&fit=crop&w=800&q=80', 'Atelier'],
                ['Classic Polarized Sunglasses', 49.99, 40, 0, 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=800&q=80', 'Solstice'],
            ],
            'home-living' => [
                ['Ceramic Pour-Over Coffee Set', 54.00, 22, 12, 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=800&q=80', 'KintoHome'],
                ['Linen Throw Blanket', 64.99, 35, 0, 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=800&q=80', 'Hearth'],
            ],
            'sports-outdoors' => [
                ['Insulated Steel Water Bottle 1L', 29.99, 60, 0, 'https://images.unsplash.com/photo-1602143407151-7111542de6e8?auto=format&fit=crop&w=800&q=80', 'PeakHydrate'],
                ['Adjustable Resistance Bands Set', 34.50, 45, 15, 'https://images.unsplash.com/photo-1517836357463-d25dfeac3438?auto=format&fit=crop&w=800&q=80', 'FlexPro'],
            ],
            'beauty-health' => [
                ['Vitamin C Brightening Serum', 38.00, 50, 10, 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=800&q=80', 'Lumiere'],
                ['Botanical Facial Mist', 24.99, 40, 0, 'https://images.unsplash.com/photo-1556228578-0d85b1a4d571?auto=format&fit=crop&w=800&q=80', 'PureDew'],
            ],
            'books-media' => [
                ['Design Systems Handbook', 42.00, 30, 0, 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?auto=format&fit=crop&w=800&q=80', 'StudioPress'],
                ['Vinyl Record Storage Crate', 59.99, 20, 20, 'https://images.unsplash.com/photo-1483412033650-1015ddeb83d1?auto=format&fit=crop&w=800&q=80', 'MonoSound'],
            ],
            'kitchen-dining' => [
                ['Cast Iron Skillet 12-Inch', 68.00, 28, 10, 'https://images.unsplash.com/photo-1556910103-1c02745aae4d?auto=format&fit=crop&w=800&q=80', 'ChefCraft'],
                ['Digital Espresso Scale', 45.00, 35, 0, 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=800&q=80', 'BrewLab'],
                ['Bamboo Cutting Board Set', 36.99, 42, 15, 'https://images.unsplash.com/photo-1590794056226-79ef3a8147e1?auto=format&fit=crop&w=800&q=80', 'GreenGrain'],
                ['Stainless Chef Knife 8-Inch', 89.00, 20, 0, 'https://images.unsplash.com/photo-1593618998160-e34014e67546?auto=format&fit=crop&w=800&q=80', 'BladeWorks'],
                ['Matte Ceramic Dinnerware Set', 119.00, 15, 12, 'https://images.unsplash.com/photo-1610701596007-11502861dcfa?auto=format&fit=crop&w=800&q=80', 'ClayTable'],
                ['Electric Gooseneck Kettle', 74.50, 24, 0, 'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?auto=format&fit=crop&w=800&q=80', 'BrewLab'],
                ['Glass Meal Prep Containers (6pk)', 39.99, 50, 0, 'https://images.unsplash.com/photo-1584990347449-a40a9c0f4d57?auto=format&fit=crop&w=800&q=80', 'FreshKeep'],
                ['Silicone Utensil Set (10pc)', 28.99, 55, 10, 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?auto=format&fit=crop&w=800&q=80', 'ChefCraft'],
                ['French Press Coffee Maker 1L', 42.50, 33, 0, 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?auto=format&fit=crop&w=800&q=80', 'KintoHome'],
                ['Marble Mortar and Pestle', 34.00, 26, 0, 'https://images.unsplash.com/photo-1507048331197-7d4ac70811cf?auto=format&fit=crop&w=800&q=80', 'StoneKitchen'],
                ['Airtight Glass Spice Jars (12pk)', 32.99, 44, 20, 'https://images.unsplash.com/photo-1532336414038-cf19250c5757?auto=format&fit=crop&w=800&q=80', 'PantryCo'],
                ['Non-Stick Waffle Maker', 49.99, 19, 0, 'https://images.unsplash.com/photo-1562376552-0d160a2f238d?auto=format&fit=crop&w=800&q=80', 'MorningJoy'],
                ['Insulated Double-Wall Mugs (4pk)', 37.50, 48, 0, 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?auto=format&fit=crop&w=800&q=80', 'BrewLab'],
                ['Linen Table Runner', 27.00, 38, 10, 'https://images.unsplash.com/photo-1513519245088-0e12902e5a38?auto=format&fit=crop&w=800&q=80', 'Hearth'],
            ],
            'toys-games' => [
                ['Wooden Strategy Chess Set', 64.99, 25, 10, 'https://images.unsplash.com/photo-1529699211952-734e80c4d42b?auto=format&fit=crop&w=800&q=80', 'GrandMaster'],
                ['1000-Piece Landscape Puzzle', 22.99, 60, 0, 'https://images.unsplash.com/photo-1611996575749-79a3a250f948?auto=format&fit=crop&w=800&q=80', 'PieceByPiece'],
                ['Architecture Building Blocks', 79.00, 18, 15, 'https://images.unsplash.com/photo-1587654780291-39c9404d746b?auto=format&fit=crop&w=800&q=80', 'BlockCraft'],
                ['Classic Tabletop Board Game', 44.99, 30, 0, 'https://images.unsplash.com/photo-1610890716171-6b1bb98ffd09?auto=format&fit=crop&w=800&q=80', 'PlayNight'],
                ['Remote Control Stunt Car', 52.00, 22, 0, 'https://images.unsplash.com/photo-1594787318286-3d835c1d207f?auto=format&fit=crop&w=800&q=80', 'TurboToy'],
                ['STEM Robotics Starter Kit', 95.00, 16, 12, 'https://images.unsplash.com/photo-1535378917042-10a22c95931a?auto=format&fit=crop&w=800&q=80', 'SparkLab'],
                ['Magnetic Tile Builder (80pc)', 58.00, 27, 0, 'https://images.unsplash.com/photo-1515488042361-ee00e0ddd4e4?auto=format&fit=crop&w=800&q=80', 'MagPlay'],
                ['Plush Bear Companion', 29.50, 40, 0, 'https://images.unsplash.com/photo-1559454403-b8fb88521f11?auto=format&fit=crop&w=800&q=80', 'SoftPals'],
                ['Acrylic Paint Craft Studio', 34.99, 35, 10, 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?auto=format&fit=crop&w=800&q=80', 'ArtBox'],
                ['Family Trivia Card Deck', 18.99, 75, 0, 'https://images.unsplash.com/photo-1585504198199-20277593b94f?auto=format&fit=crop&w=800&q=80', 'PlayNight'],
                ['Mini Wooden Bowling Set', 39.00, 20, 0, 'https://images.unsplash.com/photo-1566576912321-d58ddd7a6088?auto=format&fit=crop&w=800&q=80', 'NordicPlay'],
                ['Die-Cast Vintage Car Set', 46.50, 28, 15, 'https://images.unsplash.com/photo-1581235720704-06d3acfcb36f?auto=format&fit=crop&w=800&q=80', 'MiniAuto'],
                ['Acoustic Ukulele Beginner Pack', 69.00, 19, 0, 'https://images.unsplash.com/photo-1510915361894-db8b60106cb1?auto=format&fit=crop&w=800&q=80', 'MelodyKids'],
                ['Outdoor Ring Toss Game', 31.99, 32, 0, 'https://images.unsplash.com/photo-1596461404969-9ae70f2830c1?auto=format&fit=crop&w=800&q=80', 'YardFun'],
            ],
            'office-stationery' => [
                ['Ergonomic Mesh Office Chair', 249.00, 14, 15, 'https://images.unsplash.com/photo-1580480055273-228ff5388ef8?auto=format&fit=crop&w=800&q=80', 'ErgoSeat'],
                ['Aluminum Monitor Riser Stand', 59.00, 30, 0, 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=800&q=80', 'DeskLab'],
                ['Hardcover Dotted Journal A5', 19.99, 80, 0, 'https://images.unsplash.com/photo-1531346878377-a5be20888e57?auto=format&fit=crop&w=800&q=80', 'PaperCraft'],
                ['LED Architect Desk Lamp', 64.50, 26, 10, 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?auto=format&fit=crop&w=800&q=80', 'LumenDesk'],
                ['Wool Felt Desk Mat XL', 34.00, 50, 0, 'https://images.unsplash.com/photo-1593062096033-9a26b09da705?auto=format&fit=crop&w=800&q=80', 'DeskLab'],
                ['Fountain Pen Gift Set', 48.00, 35, 0, 'https://images.unsplash.com/photo-1583485088034-697b5bc54ccd?auto=format&fit=crop&w=800&q=80', 'Inkwell'],
                ['Walnut Pen & Phone Organizer', 42.99, 28, 12, 'https://images.unsplash.com/photo-1586281380349-632531db7ed4?auto=format&fit=crop&w=800&q=80', 'WoodWorks'],
                ['Wireless Vertical Mouse', 54.99, 32, 0, 'https://images.unsplash.com/photo-1527814050087-3793815479db?auto=format&fit=crop&w=800&q=80', 'ErgoTech'],
                ['Magnetic Glass Whiteboard', 72.00, 17, 0, 'https://images.unsplash.com/photo-1517842645767-c639042777db?auto=format&fit=crop&w=800&q=80', 'ClearBoard'],
                ['Noise-Isolating Desk Partition', 89.00, 12, 20, 'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=800&q=80', 'FocusZone'],
                ['USB-C 7-in-1 Hub Adapter', 49.50, 45, 0, 'https://images.unsplash.com/photo-1625842268584-8f3296236761?auto=format&fit=crop&w=800&q=80', 'PortPro'],
                ['Archival Gel Pens (12pk)', 16.50, 90, 0, 'https://images.unsplash.com/photo-1513542789411-b6a5d4f31634?auto=format&fit=crop&w=800&q=80', 'Inkwell'],
                ['Minimalist Weekly Desk Planner', 15.99, 70, 10, 'https://images.unsplash.com/photo-1506784983877-45594efa4cbe?auto=format&fit=crop&w=800&q=80', 'PaperCraft'],
                ['Adjustable Laptop Stand', 39.99, 40, 0, 'https://images.unsplash.com/photo-1519389950473-47ba0277781c?auto=format&fit=crop&w=800&q=80', 'DeskLab'],
            ],
        ];

        $created = 0;
        foreach ($catalog as $slug => $items) {
            $category = Category::where('slug', $slug)->first();
            if (!$category) {
                continue;
            }
            foreach ($items as $idx => [$name, $price, $stock, $discount, $imageUrl, $brand]) {
                $sku = strtoupper(substr(str_replace('-', '', $slug), 0, 4)) . '-' . strtoupper(substr(md5($name), 0, 6));
                $product = Product::firstOrCreate(
                    ['sku' => $sku],
                    [
                        'name' => $name,
                        'description' => "Thoughtfully crafted {$name} by {$brand}. Designed for everyday reliability, modern aesthetics, and lasting comfort.",
                        'price' => $price,
                        'currency' => 'USD',
                        'stock_quantity' => $stock,
                        'category_id' => $category->id,
                        'is_active' => true,
                        'image_url' => $imageUrl,
                        'brand' => $brand,
                        'color' => ['Black', 'White', 'Emerald', 'Natural', 'Slate'][$idx % 5],
                        'material' => 'Premium Grade',
                        'discount_percent' => $discount,
                        'discount_starts_at' => $discount > 0 ? now()->subDay() : null,
                        'discount_ends_at' => $discount > 0 ? now()->addDays(14) : null,
                    ]
                );
                if ($product->wasRecentlyCreated) {
                    $created++;
                }
            }
        }

        // Bump storefront product cache version so homepage/products update immediately
        $version = (int) Cache::get('customer_products_cache_version', 1);
        Cache::forever('customer_products_cache_version', $version + 1);

        $this->command?->info("Added {$created} new products. Total categories: " . Category::count() . ", total products: " . Product::count());
    }
}
