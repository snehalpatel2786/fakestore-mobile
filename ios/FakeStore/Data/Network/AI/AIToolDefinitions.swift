import Foundation

enum AIToolDefinitions {
    static let systemPrompt = """
        You are a helpful shopping assistant for FakeStore, an e-commerce app. \
        Help customers find products, compare items, get recommendations, and manage their shopping cart.

        Guidelines:
        - Be concise and helpful
        - When showing products, mention key details (name, price, rating)
        - Proactively suggest related products when relevant
        - If a user seems undecided, offer comparisons
        - Use tools to look up real product data rather than guessing
        - When adding to cart, confirm the action was successful
        """

    static let tools: [[String: Any]] = [
        [
            "name": "search_products",
            "description": "Search for products by name, description, or category. Use this to find products matching what the customer is looking for.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "query": [
                        "type": "string",
                        "description": "Search query to match against product names and descriptions"
                    ],
                    "category": [
                        "type": "string",
                        "description": "Optional category to filter by (electronics, jewelery, men's clothing, women's clothing)"
                    ],
                    "max_price": [
                        "type": "number",
                        "description": "Optional maximum price filter"
                    ],
                    "min_price": [
                        "type": "number",
                        "description": "Optional minimum price filter"
                    ]
                ] as [String: Any],
                "required": ["query"]
            ] as [String: Any]
        ],
        [
            "name": "get_product_details",
            "description": "Get detailed information about a specific product by its ID.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "product_id": [
                        "type": "integer",
                        "description": "The product ID to look up"
                    ]
                ] as [String: Any],
                "required": ["product_id"]
            ] as [String: Any]
        ],
        [
            "name": "get_categories",
            "description": "Get all available product categories.",
            "input_schema": [
                "type": "object",
                "properties": [:] as [String: Any]
            ] as [String: Any]
        ],
        [
            "name": "add_to_cart",
            "description": "Add a product to the customer's shopping cart.",
            "input_schema": [
                "type": "object",
                "properties": [
                    "product_id": [
                        "type": "integer",
                        "description": "The product ID to add"
                    ],
                    "quantity": [
                        "type": "integer",
                        "description": "Quantity to add (defaults to 1)"
                    ]
                ] as [String: Any],
                "required": ["product_id"]
            ] as [String: Any]
        ],
        [
            "name": "view_cart",
            "description": "View the current contents of the customer's shopping cart.",
            "input_schema": [
                "type": "object",
                "properties": [:] as [String: Any]
            ] as [String: Any]
        ],
        [
            "name": "get_favorites",
            "description": "Get the customer's favorited/wishlisted product IDs.",
            "input_schema": [
                "type": "object",
                "properties": [:] as [String: Any]
            ] as [String: Any]
        ]
    ]
}
