# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin Ajax requests.

# Read more: https://github.com/cyu/rack-cors

# Configure CORS for WatermelonDB Sync API
# Note: When rack-cors gem is installed, uncomment the following:

# Rails.application.config.middleware.insert_before 0, Rack::Cors do
#   allow do
#     # Allow requests from any origin in development
#     # In production, replace "*" with your actual frontend domain
#     origins "*"
#
#     resource "/api/*",
#       headers: :any,
#       methods: [:get, :post, :put, :patch, :delete, :options, :head],
#       credentials: false
#   end
# end

# Temporary CORS configuration without rack-cors gem
# This is a simple workaround until rack-cors is installed
Rails.application.config.action_dispatch.default_headers.merge!({
  "Access-Control-Allow-Origin" => "*",
  "Access-Control-Allow-Methods" => "GET, POST, PUT, PATCH, DELETE, OPTIONS, HEAD",
  "Access-Control-Allow-Headers" => "Origin, X-Requested-With, Content-Type, Accept, Authorization"
})
