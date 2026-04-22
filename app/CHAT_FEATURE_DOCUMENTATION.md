# Chat Feature Implementation

## Overview
A comprehensive chat system has been implemented for the Student-Tutor App with the following features:

## Features Implemented

### 1. **Chat List Screen** (`lib/screens/dashboard/tabs/chat_tab.dart`)
- Displays all conversations for the current user
- Different chat lists for Students (shows tutors) and Tutors (shows students)
- **Today/Older Sections**: Chats are automatically partitioned into "Today" and "Older" sections
- **Search Functionality**: Real-time search for users by name or message content
- **Unread Indicators**: Visual badge showing unread message count
- **Pull-to-Refresh**: Swipe down to reload chats
- **Role Badges**: Displays whether the chat partner is a tutor or student

### 2. **Chat List Item Widget** (`lib/widgets/chat_list_item.dart`)
Features displayed for each chat:
- **Profile Picture**: Circular avatar with fallback to initials
- **User Name**: Bold for unread messages
- **Last Message**: Preview of the latest message (max 2 lines)
- **Timestamp**: Smart time display (HH:MM for today, "Yesterday", or date)
- **Unread Indicator**: Red badge with count (shows "99+" for > 99 messages)
- **Role Badge**: Small tag showing "Tutor" or "Student"
- **Visual Highlighting**: Light background tint for chats with unread messages

### 3. **Chat Conversation Screen** (`lib/screens/chat/chat_conversation_screen.dart`)
- Full conversation view with message history
- **Message Bubbles**: Different colors for sent (blue) vs received (white) messages
- **Smart Timestamps**: Section headers for different time periods
- **Read Receipts**: Double check marks for read messages, single for sent
- **Profile Header**: Shows chat partner's name, role, and profile picture
- **Message Input**: Modern input field with send button
- **Loading States**: Proper loading indicators and error handling
- **Auto-scroll**: Automatically scrolls to bottom when new messages arrive

### 4. **Data Models**

#### `ChatMessage` Model (`lib/models/chat_message_model.dart`)
```dart
- id: Unique message identifier
- chatId: Associated chat ID
- senderId: ID of message sender
- senderName: Name of sender
- message: Message content
- timestamp: When message was sent
- isRead: Read status
```

#### `Chat` Model (`lib/models/chat_model.dart`)
```dart
- id: Unique chat identifier
- userId: Other user's ID
- userName: Other user's name
- userRole: 'student' or 'tutor'
- profilePicUrl: Profile picture URL
- lastMessage: Most recent ChatMessage
- unreadCount: Number of unread messages
- lastMessageTime: Timestamp of last message
- isToday: Helper property for partitioning
```

### 5. **Chat Service** (`lib/services/chat_service.dart`)
API methods:
- `getChats(userId, token)`: Fetch all chats for user
- `getChatMessages(chatId, token)`: Get messages for a specific chat
- `sendMessage(chatId, senderId, message, token)`: Send a new message
- `markAsRead(chatId, token)`: Mark messages as read
- `createChat(userId, otherUserId, token)`: Create new chat
- **Mock Data Support**: Built-in mock data for testing (controlled by `kBypassApiMode`)

## UI Design Highlights

### Color Scheme
- **Primary Blue**: Main actions and sent messages
- **Teal/Purple**: Role badges
- **Light Gray**: Received messages and section headers
- **Red**: Unread indicators and errors

### Smart Time Formatting
- **Today**: Shows time (e.g., "3:45 PM")
- **Yesterday**: Shows "Yesterday"
- **This Week**: Shows days ago (e.g., "3d ago")
- **Older**: Shows full date (e.g., "24/11/2025")

### Search Functionality
- Search by user name
- Search by message content
- Live filtering as you type
- Clear button to reset search
- Empty state for no results

### Sections
- **Today**: Messages from today with count badge
- **Older**: All previous messages with count badge
- Collapsible headers with message counts

## Integration

### Requirements
The chat feature integrates with:
- **AuthProvider**: Gets current user information and auth token
- **Provider**: State management for user context
- **HTTP**: API communication
- **Shared Preferences**: (via AuthProvider for token storage)

### API Endpoints Expected
```
GET  /api/chats?userId={userId}           - Get all chats
GET  /api/chats/{chatId}/messages          - Get messages
POST /api/chats/{chatId}/messages          - Send message
PUT  /api/chats/{chatId}/read              - Mark as read
POST /api/chats                             - Create new chat
```

## Testing Mode
Set `kBypassApiMode = true` in `lib/utils/constants.dart` to use mock data without backend.

Mock data includes:
- 4 sample chats (mix of students and tutors)
- Various message timestamps (today and older)
- Read/unread states
- Sample conversation messages

## Usage

### In Dashboard
The `ChatTab` is designed to be used as a tab in the main dashboard:

```dart
BottomNavigationBar(
  items: [
    // ... other tabs
    BottomNavigationBarItem(
      icon: Icon(Icons.chat),
      label: 'Messages',
    ),
  ],
)

// Then in body:
IndexedStack(
  index: _currentIndex,
  children: [
    // ... other screens
    ChatTab(),  // Your messages tab
  ],
)
```

### Opening a Chat
To open a chat from anywhere in the app:
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ChatConversationScreen(
      chat: chatObject,
    ),
  ),
);
```

## Future Enhancements
Potential additions:
1. **Real-time Updates**: WebSocket integration for instant messages
2. **Push Notifications**: Notify users of new messages
3. **Message Types**: Support images, files, voice notes
4. **Typing Indicators**: Show when other user is typing
5. **Message Reactions**: Like/react to messages
6. **Message Deletion**: Delete or edit sent messages
7. **Chat Archiving**: Archive old conversations
8. **Block/Report**: User safety features
9. **Group Chats**: Multiple participants
10. **Video/Voice Calls**: Integration with calling features

## File Structure
```
lib/
├── models/
│   ├── chat_model.dart              # Chat data model
│   └── chat_message_model.dart      # Message data model
├── screens/
│   ├── chat/
│   │   └── chat_conversation_screen.dart  # Individual chat view
│   └── dashboard/
│       └── tabs/
│           └── chat_tab.dart         # Chat list screen
├── services/
│   └── chat_service.dart            # API and mock data
└── widgets/
    └── chat_list_item.dart          # Reusable chat list item
```

## Notes
- All timestamps are stored as `DateTime` objects
- Profile pictures have fallback to user initials
- Error states include retry buttons
- Refresh functionality on both list and conversation screens
- Responsive to different screen sizes
- Follows Material Design guidelines

