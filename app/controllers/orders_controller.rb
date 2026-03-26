class OrdersController < ApplicationController
  def index
    @orders = Order.order(ordered_at: :desc)
  end
end
