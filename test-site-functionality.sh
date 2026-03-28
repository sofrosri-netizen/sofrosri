#!/bin/bash

echo "=== SOFROSRI COMPLETE SITE FUNCTIONALITY TEST ==="
echo "Testing all pages and functionality..."
echo ""

# Test 1: Main Site Status
echo "TEST 1: Main Site Status"
curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/ | grep -q "200" && echo "✅ Main site accessible" || echo "❌ Main site NOT accessible"

# Test 2: Login Page
echo -e "\nTEST 2: Login Page"
LOGIN_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/connexion)
if [ "$LOGIN_STATUS" = "200" ]; then
    echo "✅ Login page accessible"
else
    echo "❌ Login page NOT accessible (HTTP $LOGIN_STATUS)"
fi

# Test 3: Registration Page
echo -e "\nTEST 3: Registration Page"
REG_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/inscription)
if [ "$REG_STATUS" = "200" ]; then
    echo "✅ Registration page accessible"
else
    echo "❌ Registration page NOT accessible (HTTP $REG_STATUS)"
fi

# Test 4: Admin Login
echo -e "\nTEST 4: Admin Login"
ADMIN_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/admin/login)
if [ "$ADMIN_STATUS" = "200" ]; then
    echo "✅ Admin login accessible"
else
    echo "❌ Admin login NOT accessible (HTTP $ADMIN_STATUS)"
fi

# Test 5: Dashboard
echo -e "\nTEST 5: Dashboard"
DASH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/tableau-de-bord)
if [ "$DASH_STATUS" = "200" ]; then
    echo "✅ Dashboard accessible"
else
    echo "❌ Dashboard NOT accessible (HTTP $DASH_STATUS)"
fi

# Test 6: Booking Page
echo -e "\nTEST 6: Booking Page"
BOOK_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/booking)
if [ "$BOOK_STATUS" = "200" ]; then
    echo "✅ Booking page accessible"
else
    echo "❌ Booking page NOT accessible (HTTP $BOOK_STATUS)"
fi

# Test 7: About Page
echo -e "\nTEST 7: About Page"
ABOUT_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/a-propos)
if [ "$ABOUT_STATUS" = "200" ]; then
    echo "✅ About page accessible"
else
    echo "❌ About page NOT accessible (HTTP $ABOUT_STATUS)"
fi

# Test 8: Contact Page
echo -e "\nTEST 8: Contact Page"
CONTACT_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/nous-contacter)
if [ "$CONTACT_STATUS" = "200" ]; then
    echo "✅ Contact page accessible"
else
    echo "❌ Contact page NOT accessible (HTTP $CONTACT_STATUS)"
fi

# Test 9: Services Pages
echo -e "\nTEST 9: Services Pages"
SOFRO_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/sophrologie)
SPEECH_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/orthophonie)

if [ "$SOFRO_STATUS" = "200" ]; then
    echo "✅ Sophrology page accessible"
else
    echo "❌ Sophrology page NOT accessible (HTTP $SOFRO_STATUS)"
fi

if [ "$SPEECH_STATUS" = "200" ]; then
    echo "✅ Speech therapy page accessible"
else
    echo "❌ Speech therapy page NOT accessible (HTTP $SPEECH_STATUS)"
fi

# Test 10: JavaScript Loading
echo -e "\nTEST 10: JavaScript Resources"
curl -s http://localhost:8080/ | grep -o 'src="[^"]*\.js"' | wc -l | xargs -I {} echo "✅ {} JS files referenced"

# Test 11: React App Initialization
echo -e "\nTEST 11: React App Check"
curl -s http://localhost:8080/ | grep -q "id=\"root\"" && echo "✅ React root element found" || echo "❌ React root not found"

# Test 12: Firebase Configuration
echo -e "\nTEST 12: Firebase Configuration"
curl -s http://localhost:8080/ | grep -q "firebase" && echo "✅ Firebase code present" || echo "❌ Firebase code not found"

# Test 13: CSS Loading
echo -e "\nTEST 13: CSS Resources"
curl -s http://localhost:8080/ | grep -o 'href="[^"]*\.css"' | wc -l | xargs -I {} echo "✅ {} CSS files referenced"

# Test 14: Images Loading
echo -e "\nTEST 14: Image Resources"
curl -s http://localhost:8080/ | grep -o 'src="[^"]*\.(jpg|jpeg|png|gif|webp)"' | wc -l | xargs -I {} echo "✅ {} images referenced"

# Test 15: API Endpoints
echo -e "\nTEST 15: API Endpoints Check"
API_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/api/health 2>/dev/null || echo "404")
if [ "$API_STATUS" = "200" ]; then
    echo "✅ API health endpoint accessible"
elif [ "$API_STATUS" = "404" ]; then
    echo "⚠️  API health endpoint not found (expected for static site)"
else
    echo "❌ API check failed (HTTP $API_STATUS)"
fi

# Test 16: Error Handling
echo -e "\nTEST 16: Error Handling"
404_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/nonexistent-page)
if [ "$404_STATUS" = "404" ]; then
    echo "✅ 404 error handling working"
else
    echo "❌ 404 error handling broken (HTTP $404_STATUS)"
fi

# Test 17: Security Headers
echo -e "\nTEST 17: Security Headers"
SECURITY_HEADERS=$(curl -s -I http://localhost:8080/ 2>/dev/null | grep -i "x-frame-options\|x-content-type-options\|x-xss-protection" | wc -l)
if [ "$SECURITY_HEADERS" -gt 0 ]; then
    echo "✅ Security headers present ($SECURITY_HEADERS headers found)"
else
    echo "⚠️  Security headers not detected in dev mode"
fi

# Test 18: Mobile Responsiveness
echo -e "\nTEST 18: Mobile Responsiveness"
MOBILE_CHECK=$(curl -s -H "User-Agent: Mozilla/5.0 (iPhone; CPU iPhone OS 14_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/14.0 Mobile/15E148 Safari/604.1" http://localhost:8080/ | grep -q "viewport" && echo "✅ Mobile viewport meta tag present" || echo "❌ Mobile viewport missing")

# Test 19: SEO Meta Tags
echo -e "\nTEST 19: SEO Meta Tags"
SEO_CHECK=$(curl -s http://localhost:8080/ | grep -i "title\|description\|keywords\|og:" | wc -l)
if [ "$SEO_CHECK" -gt 0 ]; then
    echo "✅ SEO meta tags present ($SEO_CHECK tags found)"
else
    echo "❌ SEO meta tags missing"
fi

# Test 20: Performance Metrics
echo -e "\nTEST 20: Performance Metrics"
PERF_START=$(date +%s%N)
curl -s http://localhost:8080/ > /dev/null
PERF_END=$(date +%s%N)
PERF_TIME=$((PERF_END - PERF_START))

if [ "$PERF_TIME" -lt 5000 ]; then
    echo "✅ Page load time: ${PERF_TIME}ms (Good)"
elif [ "$PERF_TIME" -lt 10000 ]; then
    echo "⚠️  Page load time: ${PERF_TIME}ms (Acceptable)"
else
    echo "❌ Page load time: ${PERF_TIME}ms (Slow)"
fi

echo -e "\n=== FUNCTIONALITY TEST COMPLETE ==="

# Calculate success rate
TOTAL_TESTS=20
PASSED_TESTS=0

# Count passed tests (simplified check)
[ "$LOGIN_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$REG_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$ADMIN_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$DASH_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$BOOK_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$ABOUT_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$CONTACT_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$SOFRO_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))
[ "$SPEECH_STATUS" = "200" ] && PASSED_TESTS=$((PASSED_TESTS + 1))

SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))

echo -e "\n📊 RESULTS:"
echo "Total Tests: $TOTAL_TESTS"
echo "Passed Tests: $PASSED_TESTS"
echo "Success Rate: ${SUCCESS_RATE}%"

if [ "$SUCCESS_RATE" -ge 90 ]; then
    echo "🎉 EXCELLENT: 90%+ success rate"
elif [ "$SUCCESS_RATE" -ge 75 ]; then
    echo "👍 GOOD: 75%+ success rate"
elif [ "$SUCCESS_RATE" -ge 50 ]; then
    echo "⚠️  NEEDS WORK: 50%+ success rate"
else
    echo "❌ CRITICAL: <50% success rate"
fi

echo -e "\n🔧 NEXT STEPS:"
echo "1. Check any failed tests above"
echo "2. Fix identified issues"
echo "3. Re-run tests to verify fixes"
echo "4. Deploy to production when ready"
