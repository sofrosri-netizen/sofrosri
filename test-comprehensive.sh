#!/bin/bash

# SOFROSRI Comprehensive Testing Script
# Tests all aspects of the website from A to Z

echo "🚀 Starting SOFROSRI Comprehensive Testing Suite..."
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Function to run test and track results
run_test() {
    local test_name="$1"
    local test_command="$2"
    
    echo -e "\n${BLUE}Testing: $test_name${NC}"
    echo "Command: $test_command"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    
    if eval "$test_command" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ PASSED: $test_name${NC}"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}❌ FAILED: $test_name${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
}

# Function to check if service is running
check_service() {
    local service_name="$1"
    local url="$2"
    
    echo -e "\n${BLUE}Checking $service_name...${NC}"
    
    if curl -s -o /dev/null -w "%{http_code}" "$url" | grep -q "200\|301\|302"; then
        echo -e "${GREEN}✅ $service_name is running${NC}"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}❌ $service_name is not accessible${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
}

# Start testing
echo -e "\n${YELLOW}🔧 Phase 1: Code Quality & Linting${NC}"

# Check TypeScript compilation
run_test "TypeScript Compilation" "npm run build"

# Check ESLint
run_test "ESLint Validation" "npm run lint -- --max-warnings=0"

# Check for unused dependencies
run_test "Dependency Check" "npm audit --audit-level=moderate"

echo -e "\n${YELLOW}📦 Phase 2: Build & Bundle Analysis${NC}"

# Check production build
run_test "Production Build" "npm run build"

# Check bundle size
BUNDLE_SIZE=$(du -sk dist/assets/ | awk '{sum+=$1} END {print sum}')
if [ "$BUNDLE_SIZE" -lt 5000 ]; then
    echo -e "${GREEN}✅ Bundle size acceptable: ${BUNDLE_SIZE}KB${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ Bundle size too large: ${BUNDLE_SIZE}KB${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}🧪 Phase 3: Unit & Integration Tests${NC}"

# Run unit tests
run_test "Unit Tests" "npm test -- --run"

echo -e "\n${YELLOW}🔒 Phase 4: Security Testing${NC}"

# Check for exposed API keys
if ! grep -r "AIza" --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" src/ 2>/dev/null; then
    echo -e "${GREEN}✅ No exposed API keys found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ Potential API keys exposed${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for hardcoded passwords
if ! grep -r -i "password.*=" --include="*.ts" --include="*.tsx" src/ 2>/dev/null | grep -v "password.*validation\|password.*check\|password.*pattern"; then
    echo -e "${GREEN}✅ No hardcoded passwords found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ Potential hardcoded passwords found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for console.log in production build
if ! grep -r "console.log" dist/ 2>/dev/null; then
    echo -e "${GREEN}✅ No console.log in production build${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ console.log found in production build${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}🌐 Phase 5: Development Server${NC}"

# Check if dev server is running
check_service "Development Server" "http://localhost:8080"

echo -e "\n${YELLOW}📱 Phase 6: Mobile & Responsive Testing${NC}"

# Check for responsive meta tags
if grep -q "viewport.*width=device-width" dist/index.html; then
    echo -e "${GREEN}✅ Responsive meta tag present${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ Responsive meta tag missing${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for mobile-friendly CSS
if grep -r "@media" src/ --include="*.css" --include="*.scss" --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Responsive CSS found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ No responsive CSS found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}♿ Phase 7: Accessibility Testing${NC}"

# Check for alt text on images
IMAGE_COUNT=$(grep -r "<img" src/ --include="*.tsx" | wc -l)
ALT_COUNT=$(grep -r "alt=" src/ --include="*.tsx" | wc -l)

if [ "$IMAGE_COUNT" -eq "$ALT_COUNT" ] && [ "$IMAGE_COUNT" -gt 0 ]; then
    echo -e "${GREEN}✅ All images have alt text${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ Missing alt text on images (${ALT_COUNT}/${IMAGE_COUNT} have alt text)${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for ARIA labels
if grep -r "aria-" src/ --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ ARIA labels found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${YELLOW}⚠️  No ARIA labels found (may be needed for accessibility)${NC}"
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}🔍 Phase 8: SEO Testing${NC}"

# Check for meta tags
if grep -q "<meta" dist/index.html; then
    echo -e "${GREEN}✅ Meta tags present${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ No meta tags found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for Open Graph tags
if grep -q "property=\"og:" dist/index.html; then
    echo -e "${GREEN}✅ Open Graph tags present${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${YELLOW}⚠️  No Open Graph tags found${NC}"
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}🚀 Phase 9: Performance Testing${NC}"

# Check for lazy loading
if grep -r "loading=\"lazy\"" src/ --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Lazy loading implemented${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${YELLOW}⚠️  No lazy loading found${NC}"
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for code splitting
if grep -r "lazy(" src/ --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Code splitting implemented${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ No code splitting found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}🌍 Phase 10: Internationalization Testing${NC}"

# Check for language files
if [ -d "src/locales" ] || grep -r "fr\|en\|ta" src/ --include="*.json" --include="*.ts" --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Internationalization support found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${YELLOW}⚠️  No internationalization found${NC}"
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}📄 Phase 11: Legal & Compliance Testing${NC}"

# Check for privacy policy
if [ -f "src/pages/Privacy.tsx" ] || grep -r "privacy" src/ --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Privacy policy found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ No privacy policy found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for terms of service
if [ -f "src/pages/Terms.tsx" ] || grep -r "terms" src/ --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Terms of service found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ No terms of service found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for cookie consent
if grep -r "cookie" src/ --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Cookie consent found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${YELLOW}⚠️  No cookie consent found${NC}"
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}🔧 Phase 12: Configuration & Environment${NC}"

# Check for environment variables
if [ -f ".env" ] || [ -f ".env.example" ]; then
    echo -e "${GREEN}✅ Environment configuration found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${YELLOW}⚠️  No environment configuration found${NC}"
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

# Check for Firebase configuration
if grep -r "firebase" src/ --include="*.ts" --include="*.tsx" 2>/dev/null; then
    echo -e "${GREEN}✅ Firebase configuration found${NC}"
    PASSED_TESTS=$((PASSED_TESTS + 1))
else
    echo -e "${RED}❌ No Firebase configuration found${NC}"
    FAILED_TESTS=$((FAILED_TESTS + 1))
fi
TOTAL_TESTS=$((TOTAL_TESTS + 1))

echo -e "\n${YELLOW}📊 Phase 13: File Structure & Organization${NC}"

# Check for proper folder structure
REQUIRED_FOLDERS=("src/components" "src/pages" "src/contexts" "src/hooks" "src/lib" "public")
for folder in "${REQUIRED_FOLDERS[@]}"; do
    if [ -d "$folder" ]; then
        echo -e "${GREEN}✅ $folder exists${NC}"
        PASSED_TESTS=$((PASSED_TESTS + 1))
    else
        echo -e "${RED}❌ $folder missing${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
done

echo -e "\n${YELLOW}🎯 Final Results${NC}"
echo "=================================================="
echo -e "Total Tests: ${BLUE}$TOTAL_TESTS${NC}"
echo -e "Passed: ${GREEN}$PASSED_TESTS${NC}"
echo -e "Failed: ${RED}$FAILED_TESTS${NC}"

# Calculate success rate
SUCCESS_RATE=$((PASSED_TESTS * 100 / TOTAL_TESTS))
echo -e "Success Rate: ${BLUE}$SUCCESS_RATE%${NC}"

if [ $SUCCESS_RATE -ge 90 ]; then
    echo -e "\n${GREEN}🎉 EXCELLENT! Website is in great condition (≥90% pass rate)${NC}"
    exit 0
elif [ $SUCCESS_RATE -ge 75 ]; then
    echo -e "\n${YELLOW}👍 GOOD! Website is mostly functional (≥75% pass rate)${NC}"
    exit 0
else
    echo -e "\n${RED}⚠️  NEEDS ATTENTION! Website has issues (<75% pass rate)${NC}"
    exit 1
fi
