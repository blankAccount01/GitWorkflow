echo "DB_HOST=localhost" > .env && \
printf 'const key = "sk-1234567890abcdef";\nconsole.log("testing hook");\n' > test_code.js && \
dd if=/dev/zero of=test_large.bin bs=1M count=11 2>/dev/null && \
git add -f .env test_code.js test_large.bin
./precommit.sh
echo "Exit code: $?"