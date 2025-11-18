# README

Fleet Tracker

Fleet Tracker is a Ruby on Rails backend application that tracks vehicle locations in real-time. It provides endpoints to manage drivers, vehicles, and locations, supports filtered reporting, and is optimized for performance and production-readiness.

Features

Full CRUD for Drivers, Vehicles, and Locations.

Filtered reporting of locations by vehicle and timestamp:

Example: /locations/report?vehicle_id=1&start_time=2025-11-18T08:00&end_time=2025-11-18T10:00

Redis caching for frequent location queries to reduce database load.

Database indexing and eager loading to prevent N+1 query problems.

Production-ready optimizations: threaded Puma server, Rate limiting with Rack::Attack, Solid Queue background jobs, JSON API-first design.

Fully tested with RSpec, ensuring correctness of API endpoints.

Tech Stack

Backend: Ruby on Rails 8.1

Database: SQLite (development), optimized for PostgreSQL in production

Cache: Redis

Server: Puma

Background Jobs: Solid Queue

Testing: RSpec

Installation & Setup
git clone https://github.com/zayyan-u/ror-motive.git
cd myapp
bundle install
bin/rails db:setup
bin/rails server


API is available at http://localhost:3000

Example endpoint: POST /locations with payload:

{
  "location": {
    "latitude": 37.7749,
    "longitude": -122.4194,
    "timestamp": "2025-11-17T13:00:00",
    "vehicle_id": 1
  }
}

Testing
bundle exec rspec


All tests passing, covering CRUD operations and location reporting.

Next Steps / Scaling Considerations

Batch inserts for bulk location data.

Monitoring and alerting for production deployments.

Deploy on Docker with multi-threaded Puma and Redis for high concurrency.

Purpose

This project demonstrates my backend development skills in Ruby on Rails, with focus on:

Efficient database queries

API-first design

Production readiness

Caching and background jobs

Testing and maintainability
