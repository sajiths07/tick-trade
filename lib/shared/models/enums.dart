/// Direction of the last price tick relative to the previous tick.
enum PriceDirection { up, down, none }

/// Side of a simulated market order.
enum OrderSide { buy, sell }

/// Lifecycle status of a recorded order.
enum OrderStatus { filled, rejected }
