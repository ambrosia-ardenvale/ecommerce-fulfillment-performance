SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [OpenData].[ECommerceDeliveryShippingData2026](
	[order_id] [nvarchar](50) NOT NULL,
	[order_date] [date] NOT NULL,
	[customer_id] [nvarchar](50) NOT NULL,
	[customer_segment] [nvarchar](50) NOT NULL,
	[customer_city] [nvarchar](50) NOT NULL,
	[customer_country] [nvarchar](50) NOT NULL,
	[warehouse_id] [nvarchar](50) NOT NULL,
	[warehouse_city] [nvarchar](50) NOT NULL,
	[product_category] [nvarchar](50) NOT NULL,
	[product_weight_kg] [decimal](8, 2) NOT NULL,
	[order_value_usd] [decimal](10, 2) NOT NULL,
	[shipping_method] [nvarchar](50) NOT NULL,
	[carrier] [nvarchar](50) NOT NULL,
	[distance_km] [decimal](8, 2) NOT NULL,
	[promised_delivery_days] [tinyint] NOT NULL,
	[actual_delivery_days] [tinyint] NOT NULL,
	[delivery_status] [nvarchar](50) NOT NULL,
	[late_delivery] [bit] NOT NULL,
	[delivery_delay_days] [tinyint] NOT NULL,
	[shipping_cost_usd] [decimal](10, 2) NOT NULL,
	[package_size] [nvarchar](50) NOT NULL,
	[payment_method] [nvarchar](50) NOT NULL,
	[order_priority] [nvarchar](50) NOT NULL,
	[weather_condition] [nvarchar](50) NOT NULL,
	[customer_rating] [tinyint] NOT NULL,
	[return_requested] [bit] NOT NULL,
	[return_reason] [nvarchar](50) NOT NULL,
	[delivery_attempts] [tinyint] NOT NULL,
	[warehouse_processing_hours] [decimal](8, 2) NOT NULL,
	[tracking_status] [nvarchar](50) NOT NULL
) ON [PRIMARY]
GO
SET ANSI_PADDING ON
GO
ALTER TABLE [OpenData].[ECommerceDeliveryShippingData2026] ADD  CONSTRAINT [PK_ECommerceDeliveryShippingData2026] PRIMARY KEY CLUSTERED 
(
	[order_id] ASC
)WITH (STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO
