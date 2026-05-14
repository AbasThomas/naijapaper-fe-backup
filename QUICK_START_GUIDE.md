# 🚀 Quick Start Guide - Backend Integration

## For Backend Developers

### 1. **Setup NestJS Project**

```bash
npm install -g @nestjs/cli
nest new naijapaper-api
cd naijapaper-api
npm install @nestjs/typeorm typeorm pg redis ioredis
npm install @nestjs/jwt @nestjs/passport passport passport-jwt
npm install class-validator class-transformer
```

### 2. **Environment Variables**

```env
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/naijapaper

# Redis
REDIS_URL=redis://localhost:6379

# JWT
JWT_SECRET=your-secret-key
JWT_EXPIRES_IN=7d
JWT_REFRESH_SECRET=your-refresh-secret
JWT_REFRESH_EXPIRES_IN=30d

# R2/S3
R2_ACCOUNT_ID=your-account-id
R2_ACCESS_KEY_ID=your-access-key
R2_SECRET_ACCESS_KEY=your-secret-key
R2_BUCKET_NAME=naijapaper-assets

# AI
GEMINI_API_KEY=your-gemini-key
```

### 3. **Critical Endpoints to Implement First**

#### Auth (Day 1)
```typescript
POST   /auth/send-otp
POST   /auth/verify-otp
POST   /auth/refresh
```

#### Practice (Day 2)
```typescript
POST   /exams/create
POST   /exams/:id/submit
GET    /exams/:id/results
```

#### Dashboard (Day 3)
```typescript
GET    /dashboard/summary
```

### 4. **SSE Streaming Example**

```typescript
// ai.controller.ts
@Post('chats/:id/messages')
@Sse()
async sendMessage(
  @Param('id') chatId: string,
  @Body() dto: SendMessageDto,
): Observable<MessageEvent> {
  return new Observable((observer) => {
    this.aiService.streamResponse(chatId, dto.message)
      .subscribe({
        next: (chunk) => {
          observer.next({
            data: { content: chunk },
          });
        },
        complete: () => {
          observer.next({ data: '[DONE]' });
          observer.complete();
        },
        error: (err) => observer.error(err),
      });
  });
}
```

### 5. **Test with Flutter**

```bash
# Update base URL in Flutter
# lib/core/constants/api_constants.dart
static const String baseUrl = 'http://localhost:3000/api/v1';

# Run Flutter app
flutter run
```

---

## For Frontend Developers

### 1. **Update API Base URL**

```dart
// lib/core/constants/api_constants.dart
static const String baseUrl = 'https://api.naijapaper.com/api/v1';
// or for local testing:
// static const String baseUrl = 'http://10.0.2.2:3000/api/v1'; // Android emulator
// static const String baseUrl = 'http://localhost:3000/api/v1'; // iOS simulator
```

### 2. **Test Authentication**

```dart
// Test OTP flow
final authRepo = ref.read(authRepositoryProvider);

try {
  // Send OTP
  await authRepo.sendOtp('+2348012345678');
  print('OTP sent successfully');
  
  // Verify OTP
  final user = await authRepo.verifyOtp('+2348012345678', '123456');
  print('Logged in: ${user.firstName}');
} catch (e) {
  print('Error: $e');
}
```

### 3. **Test AI Streaming**

```dart
// Test AI chat with streaming
final aiRepo = ref.read(aiRepositoryProvider);

try {
  // Create chat
  final chat = await aiRepo.createChat(title: 'Test Chat');
  
  // Stream response
  String response = '';
  await for (final chunk in aiRepo.sendMessageStream(
    chatId: chat.id,
    message: 'Hello!',
    language: 'en',
  )) {
    response += chunk;
    print('Chunk: $chunk');
  }
  
  print('Complete response: $response');
} catch (e) {
  print('Error: $e');
}
```

### 4. **Test Exam Flow**

```dart
// Test exam creation and submission
final examRepo = ref.read(examRepositoryProvider);

try {
  // Create exam
  final session = await examRepo.createExam(
    examType: 'JAMB',
    subjectIds: ['math'],
    questionCount: 10,
    isTimed: true,
  );
  print('Exam created: ${session.id}');
  
  // Submit answers
  final answers = {0: 'A', 1: 'B', 2: 'C'};
  final result = await examRepo.submitExam(session.id, answers);
  print('Score: ${result.score}%');
} catch (e) {
  print('Error: $e');
}
```

### 5. **Test Offline Sync**

```dart
// Test sync service
final syncService = ref.read(syncServiceProvider);

try {
  // Check unsynced count
  final count = await syncService.getUnsyncedCount();
  print('Unsynced items: $count');
  
  // Sync all
  final result = await syncService.syncAll();
  if (result.success) {
    print('Synced ${result.syncedCount} items');
  } else {
    print('Sync failed: ${result.error}');
  }
} catch (e) {
  print('Error: $e');
}
```

---

## Common Issues & Solutions

### Issue 1: Connection Refused
**Problem:** `DioException: Connection refused`  
**Solution:** 
- Check backend is running
- Use correct IP for emulator/simulator
- Android emulator: `10.0.2.2:3000`
- iOS simulator: `localhost:3000`

### Issue 2: 401 Unauthorized
**Problem:** `UnauthorizedException: Unauthorized`  
**Solution:**
- Check JWT token is stored
- Check token is not expired
- Test refresh token flow

### Issue 3: SSE Not Streaming
**Problem:** AI responses not streaming  
**Solution:**
- Check backend SSE implementation
- Verify `Accept: text/event-stream` header
- Check response format: `data: {json}\n`

### Issue 4: Sync Conflicts
**Problem:** Sync conflicts not resolving  
**Solution:**
- Check timestamp comparison logic
- Verify conflict resolution strategy
- Test force push endpoint

---

## Testing Checklist

### Backend
- [ ] Auth endpoints working
- [ ] JWT refresh working
- [ ] Exam creation working
- [ ] Exam submission working
- [ ] Dashboard summary working
- [ ] AI SSE streaming working
- [ ] Sync batch working
- [ ] Conflict resolution working

### Frontend
- [ ] Login with OTP
- [ ] Login with Google
- [ ] Create exam
- [ ] Submit exam
- [ ] View results
- [ ] Daily drill
- [ ] AI chat streaming
- [ ] AI explanation streaming
- [ ] Upload avatar
- [ ] View leaderboard
- [ ] Offline mode
- [ ] Sync on reconnect

---

## Performance Tips

### Backend
1. **Use Redis for caching**
   - Cache dashboard summary (5 min)
   - Cache leaderboard (1 min)
   - Cache AI quota (1 min)

2. **Optimize database queries**
   - Add indexes on frequently queried fields
   - Use pagination for large datasets
   - Use database views for complex queries

3. **Rate limiting**
   - Auth endpoints: 5 req/min
   - AI endpoints: 10 req/min
   - Other endpoints: 100 req/min

### Frontend
1. **Use Riverpod caching**
   - Cache dashboard data (5 min)
   - Cache leaderboard (1 min)
   - Cache user profile (10 min)

2. **Optimize images**
   - Compress avatars before upload
   - Use cached network images
   - Lazy load images

3. **Batch operations**
   - Batch sync operations
   - Batch database writes
   - Debounce user input

---

## Deployment

### Backend (Railway)
```bash
# Install Railway CLI
npm install -g @railway/cli

# Login
railway login

# Create project
railway init

# Add PostgreSQL
railway add postgresql

# Add Redis
railway add redis

# Deploy
railway up
```

### Frontend (Firebase App Distribution)
```bash
# Build APK
flutter build apk --release

# Upload to Firebase
firebase appdistribution:distribute \
  build/app/outputs/flutter-apk/app-release.apk \
  --app YOUR_APP_ID \
  --groups testers
```

---

## Support

### Documentation
- Backend Integration: `BACKEND_INTEGRATION_COMPLETE.md`
- Implementation Summary: `IMPLEMENTATION_SUMMARY.md`
- Gap Analysis: `WHATS_LEFT_TO_BUILD.md`

### Code References
- API Constants: `lib/core/constants/api_constants.dart`
- Repositories: `lib/features/*/data/*_repository.dart`
- Domain Models: `lib/features/*/domain/*.dart`

---

**Last Updated:** May 3, 2026  
**Status:** Ready for Integration Testing
