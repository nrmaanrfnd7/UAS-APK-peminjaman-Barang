# 🔄 React vs Flutter - Perbandingan Konversi

Dokumen ini menjelaskan bagaimana fitur React dikonversi ke Flutter.

## 📊 Technology Stack

| Aspect | React (Original) | Flutter (Converted) |
|--------|------------------|---------------------|
| Language | JavaScript (JSX) | Dart |
| Framework | React 18.2 | Flutter 3.0+ |
| Routing | React Router DOM | Named Routes |
| Styling | CSS Files | Inline Styles + Theme |
| State | useState Hook | StatefulWidget + setState |
| Build Tool | Vite | Flutter SDK |
| Platform | Web Browser | Android, iOS, Web |

## 🎨 UI Components Mapping

### React → Flutter Widget

| React Component | Flutter Widget |
|----------------|----------------|
| `<div>` | `Container`, `Column`, `Row` |
| `<button>` | `ElevatedButton`, `TextButton` |
| `<input>` | `TextField`, `TextFormField` |
| `<select>` | `DropdownButton` |
| `<img>` | `Image.network`, `Image.asset` |
| `<form>` | `Form` widget |
| CSS classes | `BoxDecoration`, `TextStyle` |
| Flexbox | `Column`, `Row`, `Flex` |

## 🔧 Code Conversion Examples

### 1. Component Structure

**React:**
```jsx
import React, { useState } from 'react';

const Home = () => {
  const [searchQuery, setSearchQuery] = useState('');
  
  return (
    <div className="home-container">
      <input 
        value={searchQuery}
        onChange={(e) => setSearchQuery(e.target.value)}
      />
    </div>
  );
};
```

**Flutter:**
```dart
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: TextField(
          controller: _searchController,
        ),
      ),
    );
  }
}
```

### 2. Navigation

**React:**
```jsx
import { useNavigate } from 'react-router-dom';

const navigate = useNavigate();
navigate('/products');
```

**Flutter:**
```dart
Navigator.pushNamed(context, '/products');
```

### 3. Form Validation

**React:**
```jsx
const [errors, setErrors] = useState({});

const validateForm = () => {
  const newErrors = {};
  if (!formData.nama.trim()) {
    newErrors.nama = 'Nama wajib diisi';
  }
  setErrors(newErrors);
};
```

**Flutter:**
```dart
final _formKey = GlobalKey<FormState>();

String? _validateNama(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nama wajib diisi';
  }
  return null;
}

// In widget:
TextFormField(
  validator: _validateNama,
)
```

### 4. Styling

**React CSS:**
```css
.button {
  background-color: #FDB813;
  padding: 16px;
  border-radius: 12px;
  box-shadow: 0 4px 6px rgba(0,0,0,0.1);
}
```

**Flutter:**
```dart
ElevatedButton(
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFFFDB813),
    padding: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    elevation: 4,
    shadowColor: Colors.black12,
  ),
  child: const Text('Button'),
)
```

### 5. List Rendering

**React:**
```jsx
{products.map((product, index) => (
  <div key={product.id}>
    <img src={product.image} alt={product.name} />
    <p>{product.name}</p>
  </div>
))}
```

**Flutter:**
```dart
ListView.builder(
  itemCount: products.length,
  itemBuilder: (context, index) {
    final product = products[index];
    return Container(
      child: Column(
        children: [
          Image.network(product.image),
          Text(product.name),
        ],
      ),
    );
  },
)
```

### 6. State Management

**React:**
```jsx
const [loading, setLoading] = useState(true);

useEffect(() => {
  setTimeout(() => setLoading(false), 500);
}, []);
```

**Flutter:**
```dart
bool _isLoading = true;

@override
void initState() {
  super.initState();
  Future.delayed(const Duration(milliseconds: 500), () {
    setState(() {
      _isLoading = false;
    });
  });
}
```

### 7. Conditional Rendering

**React:**
```jsx
{loading ? (
  <div className="spinner">Loading...</div>
) : (
  <div className="content">Content here</div>
)}
```

**Flutter:**
```dart
_isLoading
  ? const Center(
      child: CircularProgressIndicator(),
    )
  : Container(
      child: const Text('Content here'),
    )
```

## 📱 Screen Conversions

### Home Screen
- **React**: CSS flexbox layout → **Flutter**: Column with padding
- **React**: onClick handlers → **Flutter**: onPressed callbacks
- **React**: useState for search → **Flutter**: TextEditingController

### Products Screen
- **React**: CSS Grid → **Flutter**: GridView.builder
- **React**: map() function → **Flutter**: itemBuilder
- **React**: CSS animations → **Flutter**: TweenAnimationBuilder

### Form Screens
- **React**: Controlled components → **Flutter**: TextFormField with controller
- **React**: onChange handlers → **Flutter**: validator functions
- **React**: Custom validation → **Flutter**: Form widget validation
- **React**: HTML date input → **Flutter**: showDatePicker

### List Screen
- **React**: filter() + map() → **Flutter**: where() + ListView.builder
- **React**: onChange search → **Flutter**: onChanged callback

## 🎯 Key Differences

### 1. State Management
- **React**: Hooks (useState, useEffect)
- **Flutter**: StatefulWidget dengan setState()

### 2. Styling
- **React**: External CSS files dengan classes
- **Flutter**: Inline styles dengan Widget properties

### 3. Routing
- **React**: Component-based routing
- **Flutter**: Named routes dengan MaterialApp

### 4. Images
- **React**: <img src="url" />
- **Flutter**: Image.network('url') dengan error builder

### 5. Forms
- **React**: Controlled components dengan state
- **Flutter**: TextEditingController dengan Form widget

### 6. Animations
- **React**: CSS transitions & animations
- **Flutter**: AnimationController & Tween animations

## ✨ Flutter Advantages

1. **Performance**: Compiled to native code (60fps smooth)
2. **Hot Reload**: Instant UI updates without losing state
3. **Single Codebase**: Android + iOS + Web
4. **Rich Widgets**: Material & Cupertino out of the box
5. **Type Safety**: Strong typing dengan Dart
6. **Native Feel**: Platform-specific behaviors

## 📦 Dependencies Comparison

### React (package.json)
```json
{
  "react": "^18.2.0",
  "react-router-dom": "^6.20.0",
  "vite": "^5.0.0"
}
```

### Flutter (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter
  intl: ^0.18.1
```

## 🚀 Performance

| Metric | React Web | Flutter Mobile |
|--------|-----------|----------------|
| Initial Load | ~2-3s | <1s (native) |
| Hot Reload | 1-2s | <1s |
| Bundle Size | ~200KB (minified) | ~20MB (APK) |
| Animation FPS | 30-60fps | 60fps |
| Platform | Browser only | Native Android/iOS |

## 🎓 Learning Curve

- **React to Flutter**: Moderate
  - Similar concepts (components, state, props)
  - Different syntax & patterns
  - Widget tree vs JSX
  - Dart vs JavaScript

## 📝 Migration Checklist

- [x] Convert components to widgets
- [x] Replace CSS with Flutter styling
- [x] Convert routing to named routes
- [x] Replace hooks with StatefulWidget
- [x] Convert form handling
- [x] Replace CSS animations with Flutter animations
- [x] Test all screens
- [x] Validate all forms
- [x] Test navigation flow
- [x] Add loading states
- [x] Implement search functionality

## 🎯 Rekomendasi

### Gunakan React jika:
- Target platform hanya web
- Tim sudah familiar dengan JavaScript
- Need SEO optimization
- Rapid prototyping

### Gunakan Flutter jika:
- Target platform mobile (Android/iOS)
- Performance critical
- Need native look & feel
- Single codebase for multiple platforms
- Rich animations required

---

**Conclusion**: Konversi dari React ke Flutter berhasil dengan semua fitur dan design yang dipertahankan! 🎉
