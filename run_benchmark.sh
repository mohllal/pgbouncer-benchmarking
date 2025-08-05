#!/bin/bash

echo "============================================================"
echo "PGBENCH TESTS - Direct PostgreSQL vs PgBouncer"  
echo "============================================================"

# Wait for PostgreSQL to be ready
echo "Waiting for PostgreSQL to be ready..."
until pg_isready -h postgres -p 5432 -U user -d pgbench_test; do
  echo "PostgreSQL is unavailable - sleeping"
  sleep 2
done

# Wait for PgBouncer to be ready
echo "Waiting for PgBouncer to be ready..."
until pg_isready -h pgbouncer -p 6432 -U user -d pgbench_test; do
  echo "PgBouncer is unavailable - sleeping"
  sleep 2
done

echo "All services ready! Starting benchmarks..."
echo ""

# Initialize pgbench tables (using direct connection)
echo "Initializing pgbench tables..."
pgbench -h postgres -p 5432 -U user -d pgbench_test -i -s 50

echo ""
echo "==========================================="
echo "PHASE 1: DIRECT POSTGRESQL TESTS"
echo "==========================================="

Test 1: Light load - Direct
echo ""
echo "Test 1: Direct PostgreSQL - Light load (10 clients, 200 transactions)"
pgbench -h postgres -p 5432 -U user -d pgbench_test -c 10 -t 200 -r --connect > /benchmark_results/direct_light_load_$(date +%Y%m%d_%H%M%S).txt

# Test 2: Medium load - Direct  
echo "Test 2: Direct PostgreSQL - Medium load (25 clients, 500 transactions)"
pgbench -h postgres -p 5432 -U user -d pgbench_test -c 25 -t 500 -r --connect > /benchmark_results/direct_medium_load_$(date +%Y%m%d_%H%M%S).txt

# Test 3: Heavy load - Direct
echo "Test 3: Direct PostgreSQL - Heavy load (50 clients, 1000 transactions)"
pgbench -h postgres -p 5432 -U user -d pgbench_test -c 50 -t 1000 -r --connect > /benchmark_results/direct_heavy_load_$(date +%Y%m%d_%H%M%S).txt

# Test 4: Stress test - Direct  
echo "Test 4: Direct PostgreSQL - Stress test (80 clients, 60 seconds)"
pgbench -h postgres -p 5432 -U user -d pgbench_test -c 80 -T 60 -r --connect > /benchmark_results/direct_stress_test_$(date +%Y%m%d_%H%M%S).txt

echo ""
echo "Direct PostgreSQL tests completed!"
echo ""
echo "Waiting 30 seconds before PgBouncer tests..."
sleep 30

echo ""
echo "==========================================="
echo "PHASE 2: PGBOUNCER TESTS"
echo "==========================================="

# Test 1: Light load - PgBouncer
echo ""
echo "Test 1: PgBouncer - Light load (10 clients, 200 transactions)"
pgbench -h pgbouncer -p 6432 -U user -d pgbench_test -c 10 -t 200 -r --connect > /benchmark_results/pgbouncer_light_load_$(date +%Y%m%d_%H%M%S).txt

# Test 2: Medium load - PgBouncer
echo "Test 2: PgBouncer - Medium load (25 clients, 500 transactions)"
pgbench -h pgbouncer -p 6432 -U user -d pgbench_test -c 25 -t 500 -r --connect > /benchmark_results/pgbouncer_medium_load_$(date +%Y%m%d_%H%M%S).txt

# Test 3: Heavy load - PgBouncer
echo "Test 3: PgBouncer - Heavy load (50 clients, 1000 transactions)"
pgbench -h pgbouncer -p 6432 -U user -d pgbench_test -c 50 -t 1000 -r --connect > /benchmark_results/pgbouncer_heavy_load_$(date +%Y%m%d_%H%M%S).txt

# Test 4: Stress test - PgBouncer
echo "Test 4: PgBouncer - Stress test (80 clients, 60 seconds)"
pgbench -h pgbouncer -p 6432 -U user -d pgbench_test -c 80 -T 60 -r --connect > /benchmark_results/pgbouncer_stress_test_$(date +%Y%m%d_%H%M%S).txt

echo ""
echo "============================================================"
echo "ALL BENCHMARK TESTS COMPLETED!"
echo "============================================================"
echo "Results saved to /benchmark_results/"
echo ""

# Keep container running for analysis
tail -f /dev/null