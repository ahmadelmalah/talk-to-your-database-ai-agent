customers = ["Alice Johnson", "Bob Smith", "Carol White", "David Brown", "Eva Martinez",
             "Frank Lee", "Grace Kim", "Henry Wilson", "Ivy Chen", "Jack Davis"]

products = [
  { name: "Laptop", price: 999.99 },
  { name: "Keyboard", price: 79.99 },
  { name: "Mouse", price: 29.99 },
  { name: "Monitor", price: 349.99 },
  { name: "Headphones", price: 149.99 },
  { name: "Webcam", price: 69.99 },
  { name: "USB Hub", price: 39.99 },
  { name: "Desk Lamp", price: 44.99 },
  { name: "Chair", price: 299.99 },
  { name: "Mousepad", price: 14.99 }
]

statuses = ["pending", "confirmed", "shipped", "delivered", "cancelled"]

30.times do |i|
  product = products.sample
  Order.create!(
    customer_name: customers.sample,
    product: product[:name],
    quantity: rand(1..10),
    unit_price: product[:price],
    status: statuses.sample,
    ordered_at: rand(30).days.ago
  )
end

puts "Seeded #{Order.count} orders."
