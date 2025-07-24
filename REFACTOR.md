# 🔧 REFACTOR.md - Systematic Code Improvement Plan

> **Status**: Active Development Phase - Breaking changes acceptable  
> **Priority**: Address architectural violations while preserving functionality  
> **Timeline**: Implement incrementally during feature development

---

## 📋 **REMAINING CLAUDE.MD VIOLATIONS TO ADDRESS**

### 🔴 **HIGH PRIORITY - Business Logic Mixed in Widgets**

#### **1. Real-Time Force Chart Widget** ⚠️ **COMPLEX**
**File**: `lib/features/train/presentation/widgets/real_time_force_chart.dart`  
**Lines**: 65-256 (190+ lines of algorithms)  
**Violation**: Complex data processing and optimization algorithms in widget

**Business Logic to Extract**:
- Advanced data change detection algorithm (`_hasSignificantDataChange()`)
- Chart data buffering and resampling logic
- Real-time update throttling with timing calculations
- Performance optimization strategies (memory management)
- Data window analysis and visible range calculations

**Recommended Refactoring**:
```dart
// Create domain service
lib/features/train/domain/services/
├── chart_data_optimization_service.dart
├── chart_performance_monitor.dart
└── chart_data_buffer_manager.dart

// Extract to use cases
lib/features/train/domain/usecases/
├── process_chart_data_usecase.dart
├── optimize_chart_display_usecase.dart
└── monitor_chart_performance_usecase.dart
```

**Implementation Strategy**:
1. **Phase 1**: Extract `ChartDataOptimizationService` with core algorithms
2. **Phase 2**: Create use cases for chart data processing
3. **Phase 3**: Refactor widget to use services (keep UI logic only)
4. **Phase 4**: Add comprehensive unit tests for extracted logic

**Complexity**: 🔴 **HIGH** - Critical path functionality, requires careful testing

---

#### **2. OTP Input Widget** ✅ **PARTIALLY COMPLETE**
**File**: `lib/features/auth/presentation/widgets/otp_input_widget.dart`  
**Lines**: 276-473  
**Status**: Already uses `OtpProcessingService` - needs verification

**Remaining Business Logic**:
- Complex input state management with previous value tracking
- Auto-verification scheduling with debouncing logic
- Timeout handling and retry mechanisms (if not in service)

**Action Required**:
- ✅ **Audit existing `OtpProcessingService`** to ensure all business logic is extracted
- ❓ **Verify widget only handles UI events and state updates**

---

#### **3. Calibration Widget** 🟡 **MEDIUM**
**File**: `lib/features/device/presentation/widgets/calibration_widget.dart`  
**Lines**: 484-518  
**Violation**: Calibration flow control and weight validation

**Business Logic to Extract**:
- Complex button enablement logic based on calibration states
- Calibration workflow orchestration (`_handleButtonPress()`)
- Weight validation and range checking against `BleConstants`

**Recommended Refactoring**:
```dart
// Create domain service
lib/features/device/domain/services/
└── calibration_workflow_service.dart

// Extract business rules
lib/features/device/domain/entities/
└── calibration_business_rules.dart
```

**Implementation Strategy**:
1. Extract calibration state determination logic
2. Create workflow service for button state management
3. Move weight validation to domain layer
4. Widget becomes pure UI event handler

**Complexity**: 🟡 **MEDIUM** - Well-contained logic, straightforward extraction

---

#### **4. Climbing Grade Picker Widget** 🟡 **MEDIUM**
**File**: `lib/features/profile/presentation/widgets/climbing_grade_picker_widget.dart`  
**Lines**: 58-115  
**Violation**: Grade selection business rules

**Business Logic to Extract**:
- Complex grade availability calculation based on scale selection
- "I don't know" option insertion logic with conditional availability
- Grade validation and reset logic when scales change

**Recommended Refactoring**:
```dart
// Create domain service
lib/features/profile/domain/services/
└── climbing_grade_business_service.dart

// Extract grade relationships
lib/features/profile/domain/entities/
└── climbing_grade_rules.dart
```

**Complexity**: 🟡 **MEDIUM** - Domain-specific rules, clear extraction path

---

#### **5. Profile Edit Form** 🟢 **LOW**
**File**: `lib/features/profile/presentation/widgets/profile_edit_form.dart`  
**Lines**: 142-152, 98-120  
**Violation**: Unit conversion and data transformation

**Business Logic to Extract**:
- Imperial/metric unit conversion logic using `UnitConversionService`
- Complex display formatting based on unit preferences
- Profile data validation and transformation logic

**Action Required**:
- ✅ **Verify `UnitConversionService` handles all conversion logic**
- ❓ **Move remaining display formatting to presentation utilities**

---

### 🟡 **MEDIUM PRIORITY - Additional Architecture Improvements**

#### **6. Training Type Classification Logic**
**File**: `lib/features/train/presentation/pages/training_session_page.dart`  
**Lines**: 303-340  
**Status**: ✅ **FIXED** with `TrainingStrings` constants

**Remaining Issues**:
- Training mode initialization rules for "playground" type
- Training type to icon mapping (could be in domain)

**Recommended**:
```dart
// Consider moving to domain
lib/features/train/domain/services/
└── training_type_service.dart
```

---

#### **7. Device Management Logic**
**Files**: Various BLE widget files  
**Issues**: Device initialization and connection management scattered

**Recommended Consolidation**:
```dart
// Centralize device business logic
lib/features/device/domain/services/
├── device_initialization_service.dart
├── device_connection_orchestrator.dart
└── device_capability_analyzer.dart
```

---

## 🎯 **IMPLEMENTATION ROADMAP**

### **Phase 1: Foundation (Week 1-2)**
**Goal**: Set up proper domain services architecture

**Tasks**:
1. ✅ Create missing domain service structure
2. ✅ Audit existing services (`OtpProcessingService`, `UnitConversionService`)
3. ❓ Document service interfaces and contracts
4. ❓ Set up unit testing framework for domain services

### **Phase 2: Low-Risk Extractions (Week 3-4)**
**Goal**: Extract straightforward business logic

**Priority Order**:
1. **Profile Edit Form** - Unit conversion verification
2. **Climbing Grade Picker** - Grade business rules
3. **Calibration Widget** - Workflow orchestration
4. **Training Type Classification** - Domain service creation

### **Phase 3: Complex Extractions (Week 5-8)**
**Goal**: Tackle the major chart widget refactoring

**Approach**:
1. **Create comprehensive tests** for existing chart behavior
2. **Extract data processing algorithms** incrementally
3. **Refactor widget** to use services while maintaining UI behavior
4. **Performance testing** to ensure no regressions

### **Phase 4: Integration & Testing (Week 9-10)**
**Goal**: Ensure all refactoring maintains functionality

**Validation**:
1. **End-to-end testing** of all refactored components
2. **Performance benchmarking** of chart and device widgets
3. **Code review** for clean architecture compliance
4. **Documentation update** for new domain services

---

## 🧪 **TESTING STRATEGY**

### **For Each Extraction**:
```dart
// 1. Unit Tests for Domain Services
test('ChartDataOptimizationService should detect significant changes', () {
  // Test business logic in isolation
});

// 2. Widget Tests for UI Behavior
testWidgets('RealTimeForceChart should update when data changes', (tester) {
  // Test UI behavior with mocked services
});

// 3. Integration Tests for End-to-End Flow
testWidgets('Training session should display live chart data', (tester) {
  // Test complete user journey
});
```

### **Performance Benchmarks**:
- **Chart rendering performance** - maintain <16ms frame times
- **Memory usage** - no memory leaks in data processing
- **CPU usage** - efficient algorithms for real-time updates

---

## 🎨 **ARCHITECTURAL PATTERNS TO FOLLOW**

### **Domain Service Pattern**:
```dart
// Pure business logic, no UI dependencies
class ChartDataOptimizationService {
  ChartProcessingResult optimizeForDisplay(ChartProcessingRequest request);
  bool hasSignificantDataChange(List<double> current, List<double> previous);
  List<FlSpot> bufferAndResample(List<double> rawData);
}
```

### **Use Case Pattern**:
```dart
// Orchestrates domain services for specific user actions
class ProcessChartDataUseCase {
  final ChartDataOptimizationService _optimizationService;
  final ChartPerformanceMonitor _performanceMonitor;
  
  Future<ChartData> call(ProcessChartDataParams params);
}
```

### **Widget Pattern**:
```dart
// Pure UI logic, delegates business decisions to controllers
class RealTimeForceChart extends ConsumerWidget {
  Widget build(BuildContext context, WidgetRef ref) {
    final chartController = ref.watch(chartControllerProvider);
    // Only UI rendering and event handling
  }
}
```

---

## 🚨 **RISK MITIGATION**

### **High-Risk Areas**:
1. **Real-Time Chart Performance** - Critical user experience
2. **BLE Device Communication** - Hardware integration complexity
3. **Authentication Flow** - Security-sensitive logic

### **Mitigation Strategies**:
1. **Feature Flags** - Roll out refactoring incrementally
2. **A/B Testing** - Compare old vs new implementations
3. **Monitoring** - Track performance metrics during rollout
4. **Rollback Plan** - Quick revert capability for each phase

### **Success Metrics**:
- ✅ **Flutter Analyze**: No new violations introduced
- ✅ **Performance**: No regression in chart rendering
- ✅ **Functionality**: All user journeys preserved
- ✅ **Code Quality**: Improved testability and maintainability

---

## 📚 **REFERENCE ARCHITECTURE**

### **Clean Architecture Compliance Checklist**:
- ✅ **Presentation Layer**: Only UI logic and event handling
- ✅ **Domain Layer**: Business rules, entities, and services
- ✅ **Data Layer**: External service interactions
- ✅ **Dependencies**: Always point inward (Presentation → Domain → Data)

### **CLAUDE.md Compliance Targets**:
- ✅ **No business logic in widgets**
- ✅ **Proper error handling in all async operations**
- ✅ **Consistent use of copyWith() for state mutations**
- ✅ **Theme system usage throughout**
- ✅ **Responsive utilities for all dimensions**

---

*Last Updated: 2025-01-24*  
*Next Review: After Phase 1 completion*