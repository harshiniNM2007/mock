import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:medcabinet/app.dart';
import 'package:medcabinet/models/medicine.dart';
import 'package:medcabinet/screens/alerts_screen.dart';
import 'package:medcabinet/screens/home_dashboard_screen.dart';
import 'package:medcabinet/screens/medicines_screen.dart';
import 'package:medcabinet/services/local_medicine_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Finder navigationLabel(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

  Finder dashboardList() => find
      .descendant(
        of: find.byType(HomeDashboardScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  Finder medicinesList() => find
      .descendant(
        of: find.byType(MedicinesScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  Finder alertsList() => find
      .descendant(
        of: find.byType(AlertsScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Future<void> selectExpiryDate(WidgetTester tester) async {
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final dateButton = find.text('Select expiry date');
    await tester.ensureVisible(dateButton);
    await tester.tap(dateButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  Future<void> chooseFilterOption(
    WidgetTester tester,
    String key,
    String option,
  ) async {
    final dropdown = find.byKey(ValueKey(key));
    if (dropdown.evaluate().isEmpty) {
      await tester.drag(medicinesList(), const Offset(0, 2000));
      await tester.pumpAndSettle();
    }
    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Older saved medicine records remain readable', () {
    final medicine = Medicine.fromJson({
      'id': 'legacy',
      'name': 'Legacy medicine',
      'dosage': '25 mg',
      'quantity': 4,
      'member': 'Me',
      'expiryDate': '2027-01-15T00:00:00.000',
    });

    expect(medicine.type, MedicineType.other);
    expect(medicine.strength, '25 mg');
    expect(medicine.storageLocation, isEmpty);
    expect(medicine.barcode, isEmpty);
  });

  test('Medicine details and expiry dates persist in local storage', () async {
    final medicine = Medicine(
      id: 'persistent',
      name: 'Persistent medicine',
      type: MedicineType.tablet,
      strength: '20 mg',
      quantity: 5,
      member: 'Me',
      expiryDate: DateTime(2028, 4, 12),
      storageLocation: 'Bathroom cabinet',
      barcode: '1234567890123',
    );

    await LocalMedicineStorage().save([medicine]);

    final restored = await LocalMedicineStorage().load();
    expect(restored, hasLength(1));
    expect(restored.single.toJson(), medicine.toJson());
    expect(restored.single.barcode, '1234567890123');
  });

  testWidgets('All navigation destinations and shortcuts open their screens', (
    tester,
  ) async {
    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();

    expect(find.text('MedCabinet'), findsOneWidget);
    expect(
      find.text('Welcome! Your family’s medicine cabinet, at a glance.'),
      findsOneWidget,
    );
    for (final destination in [
      'Home',
      'Medicines',
      'First Aid',
      'Alerts',
      'Settings',
    ]) {
      expect(navigationLabel(destination), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('No medicines added yet'),
      250,
      scrollable: dashboardList(),
    );
    expect(find.text('No medicines added yet'), findsOneWidget);
    await tester.tap(find.text('Add a medicine'));
    await tester.pumpAndSettle();
    expect(find.text('Your cabinet'), findsOneWidget);
    await tester.tap(navigationLabel('Home'));
    await tester.pumpAndSettle();

    await tester.tap(navigationLabel('Medicines'));
    await tester.pumpAndSettle();
    expect(find.text('Your cabinet'), findsOneWidget);
    expect(find.text('Add medicine'), findsOneWidget);

    await tester.tap(navigationLabel('First Aid'));
    await tester.pumpAndSettle();
    expect(find.text('Quick reference'), findsOneWidget);

    await tester.tap(navigationLabel('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('No alerts yet'), findsOneWidget);

    await tester.tap(navigationLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Dark appearance'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(navigationLabel('Home'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.descendant(
        of: find.byType(HomeDashboardScreen),
        matching: find.byType(ListView),
      ),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('First aid'));
    await tester.pumpAndSettle();
    expect(find.text('Quick reference'), findsOneWidget);
  });

  testWidgets('Medicine form reports missing and invalid required details', (
    tester,
  ) async {
    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();
    await tester.tap(navigationLabel('Medicines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add medicine'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a medicine name'), findsOneWidget);
    expect(find.text('Enter the medicine strength'), findsOneWidget);
    expect(find.text('Enter where this medicine is stored'), findsOneWidget);
    expect(find.text('Select an expiry date'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Test medicine');
    await tester.enterText(find.byType(TextFormField).at(1), '10 mg');
    await tester.enterText(find.byType(TextFormField).at(2), '-1');
    await tester.enterText(find.byType(TextFormField).at(4), 'Cabinet shelf');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a whole number of 0 or more'), findsOneWidget);
    expect(find.text('Select an expiry date'), findsOneWidget);
    expect(await LocalMedicineStorage().load(), isEmpty);

    await tester.enterText(find.byType(TextFormField).at(2), '0');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await selectExpiryDate(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final savedMedicines = await LocalMedicineStorage().load();
    expect(savedMedicines, hasLength(1));
    expect(savedMedicines.single.quantity, 0);
  });

  testWidgets('Adding a medicine saves it and updates family reminders', (
    tester,
  ) async {
    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();
    await tester.tap(navigationLabel('Medicines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add medicine'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Home test medicine',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '10 mg');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.enterText(find.byType(TextFormField).at(3), 'Alex');
    await tester.enterText(find.byType(TextFormField).at(4), 'Hallway cabinet');
    await tester.tap(find.byType(DropdownButtonFormField<MedicineType>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Capsule').last);
    await tester.ensureVisible(find.byType(TextFormField).at(5));
    await tester.enterText(find.byType(TextFormField).at(5), '1234567890123');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await selectExpiryDate(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final savedMedicines = await LocalMedicineStorage().load();
    expect(savedMedicines, hasLength(1));
    expect(savedMedicines.single.member, 'Alex');
    expect(savedMedicines.single.type, MedicineType.capsule);
    expect(savedMedicines.single.strength, '10 mg');
    expect(savedMedicines.single.storageLocation, 'Hallway cabinet');
    expect(savedMedicines.single.barcode, '1234567890123');
    await tester.scrollUntilVisible(
      find.text('Capsule · 10 mg'),
      200,
      scrollable: medicinesList(),
    );
    expect(find.text('Capsule · 10 mg'), findsWidgets);
    expect(find.text('Stored in Hallway cabinet'), findsWidgets);

    await tester.scrollUntilVisible(
      find.text('Home test medicine'),
      200,
      scrollable: medicinesList(),
    );
    expect(find.text('Home test medicine'), findsWidgets);
    final searchField = find.byType(TextField);
    await tester.ensureVisible(searchField);
    await tester.pumpAndSettle();
    expect(find.text('Search medicines by name'), findsOneWidget);
    await tester.enterText(searchField, 'home test');
    await tester.pump();
    expect(find.text('Home test medicine'), findsWidgets);
    await tester.enterText(searchField, 'capsule');
    await tester.pump();
    expect(find.text('No medicines found'), findsOneWidget);
    await tester.enterText(searchField, 'not in cabinet');
    await tester.pump();
    expect(find.text('No medicines found'), findsOneWidget);
    await tester.enterText(searchField, '');
    await tester.pump();

    await tester.tap(navigationLabel('Home'));
    await tester.pumpAndSettle();
    final totalMedicinesCard = find.ancestor(
      of: find.text('Total medicines'),
      matching: find.byType(Card),
    );
    expect(
      find.descendant(of: totalMedicinesCard, matching: find.text('1')),
      findsOneWidget,
    );
    expect(find.text('Low stock'), findsWidgets);

    await tester.tap(navigationLabel('Alerts'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Running low'),
      200,
      scrollable: alertsList(),
    );
    expect(find.text('Running low'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertsScreen),
        matching: find.text('Home test medicine'),
      ),
      findsWidgets,
    );
  });

  testWidgets('Dashboard statistics and reminders reflect saved medicines', (
    tester,
  ) async {
    final today = DateTime.now();
    await LocalMedicineStorage().save([
      Medicine(
        id: 'expired',
        name: 'Expired medicine',
        type: MedicineType.tablet,
        strength: '10 mg',
        quantity: 2,
        member: 'Me',
        expiryDate: today.subtract(const Duration(days: 4)),
        storageLocation: 'Kitchen cabinet',
      ),
      Medicine(
        id: 'expiring',
        name: 'Expiring medicine',
        type: MedicineType.capsule,
        strength: '20 mg',
        quantity: 8,
        member: 'Me',
        expiryDate: today.add(const Duration(days: 8)),
        storageLocation: 'Kitchen cabinet',
      ),
      Medicine(
        id: 'low',
        name: 'Low stock medicine',
        type: MedicineType.liquid,
        strength: '5 ml',
        quantity: 3,
        member: 'Me',
        expiryDate: today.add(const Duration(days: 180)),
        storageLocation: 'Fridge',
      ),
      Medicine(
        id: 'normal',
        name: 'Regular medicine',
        type: MedicineType.tablet,
        strength: '50 mg',
        quantity: 12,
        member: 'Me',
        expiryDate: today.add(const Duration(days: 180)),
        storageLocation: 'Bedroom drawer',
      ),
    ]);

    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();

    await tester.tap(navigationLabel('Medicines'));
    await tester.pumpAndSettle();
    final medicinesScreen = find.byType(MedicinesScreen);
    final expiredMedicine = find.descendant(
      of: medicinesScreen,
      matching: find.text('Expired medicine'),
    );
    await tester.scrollUntilVisible(
      expiredMedicine,
      250,
      scrollable: medicinesList(),
    );
    expect(expiredMedicine, findsOneWidget);
    expect(
      find.descendant(
        of: medicinesScreen,
        matching: find.text('For Me  ·  2 left'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: medicinesScreen,
        matching: find.text('Expired medicines'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: medicinesScreen,
        matching: find.text('Expiring soon'),
      ),
      findsOneWidget,
    );
    final visibleMedicineDetails = {
      'Expiring medicine': 'For Me  ·  8 left',
      'Low stock medicine': 'For Me  ·  3 left',
      'Regular medicine': 'For Me  ·  12 left',
    };
    for (final entry in visibleMedicineDetails.entries) {
      final medicineName = find.descendant(
        of: medicinesScreen,
        matching: find.text(entry.key),
      );
      await tester.scrollUntilVisible(
        medicineName,
        250,
        scrollable: medicinesList(),
      );
      expect(medicineName, findsOneWidget);
      expect(
        find.descendant(of: medicinesScreen, matching: find.text(entry.value)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: medicinesScreen,
          matching: find.textContaining('Expires'),
        ),
        findsWidgets,
      );
    }

    await tester.tap(navigationLabel('Home'));
    await tester.pumpAndSettle();
    final dashboard = find.byType(HomeDashboardScreen);
    final statistics = find.descendant(
      of: dashboard,
      matching: find.byType(GridView),
    );
    expect(
      find.descendant(of: statistics, matching: find.text('4')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: statistics, matching: find.text('2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: statistics, matching: find.text('1')),
      findsNWidgets(2),
    );
    await tester.scrollUntilVisible(
      find.descendant(of: dashboard, matching: find.text('Expiring medicine')),
      250,
      scrollable: dashboardList(),
    );
    expect(find.text('Expiring medicine'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.descendant(of: dashboard, matching: find.text('Expired medicine')),
      250,
      scrollable: dashboardList(),
    );
    expect(find.text('Expired medicine'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Disposal reminder:'),
      250,
      scrollable: dashboardList(),
    );
    expect(find.textContaining('Disposal reminder:'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.descendant(of: dashboard, matching: find.text('Low stock medicine')),
      250,
      scrollable: dashboardList(),
    );
    expect(find.text('Low stock medicine'), findsOneWidget);
  });

  testWidgets('Alerts shows separate expiry warnings and every expiry date', (
    tester,
  ) async {
    final today = DateTime.now();
    final expiredDate = today.subtract(const Duration(days: 3));
    final expiringDate = today.add(const Duration(days: 5));
    final laterDate = today.add(const Duration(days: 90));
    await LocalMedicineStorage().save([
      Medicine(
        id: 'expired-alert',
        name: 'Expired alert medicine',
        type: MedicineType.tablet,
        strength: '10 mg',
        quantity: 8,
        member: 'Me',
        expiryDate: expiredDate,
        storageLocation: 'Cabinet',
      ),
      Medicine(
        id: 'soon-alert',
        name: 'Soon alert medicine',
        type: MedicineType.capsule,
        strength: '20 mg',
        quantity: 8,
        member: 'Me',
        expiryDate: expiringDate,
        storageLocation: 'Cabinet',
      ),
      Medicine(
        id: 'later-alert',
        name: 'Later expiry medicine',
        type: MedicineType.liquid,
        strength: '5 ml',
        quantity: 8,
        member: 'Me',
        expiryDate: laterDate,
        storageLocation: 'Fridge',
      ),
    ]);

    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();
    await tester.tap(navigationLabel('Alerts'));
    await tester.pumpAndSettle();

    for (final section in [
      'Expired medicines',
      'Expiring soon (next 30 days)',
      'Upcoming expiry dates',
    ]) {
      await tester.scrollUntilVisible(
        find.text(section),
        200,
        scrollable: alertsList(),
      );
      expect(find.text(section), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('Expired alert medicine'),
      200,
      scrollable: alertsList(),
    );
    expect(find.text('Expired ${formatDate(expiredDate)}'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Soon alert medicine'),
      200,
      scrollable: alertsList(),
    );
    expect(
      find.text('Expires in 5 days · ${formatDate(expiringDate)}'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Later expiry medicine'),
      200,
      scrollable: alertsList(),
    );
    expect(find.text('Expires ${formatDate(laterDate)}'), findsOneWidget);
  });

  testWidgets('Medicine category, status, and sort filters work together', (
    tester,
  ) async {
    final today = DateTime.now();
    await LocalMedicineStorage().save([
      Medicine(
        id: 'expired-tablet',
        name: 'Expired tablet',
        type: MedicineType.tablet,
        strength: '10 mg',
        quantity: 2,
        member: 'Me',
        expiryDate: today.subtract(const Duration(days: 5)),
        storageLocation: 'Cabinet',
      ),
      Medicine(
        id: 'expired-capsule',
        name: 'Older expired capsule',
        type: MedicineType.capsule,
        strength: '20 mg',
        quantity: 4,
        member: 'Me',
        expiryDate: today.subtract(const Duration(days: 20)),
        storageLocation: 'Cabinet',
      ),
      Medicine(
        id: 'expiring-liquid',
        name: 'Expiring liquid',
        type: MedicineType.liquid,
        strength: '5 ml',
        quantity: 1,
        member: 'Me',
        expiryDate: today.add(const Duration(days: 7)),
        storageLocation: 'Fridge',
      ),
      Medicine(
        id: 'current-tablet',
        name: 'Current tablet',
        type: MedicineType.tablet,
        strength: '50 mg',
        quantity: 8,
        member: 'Me',
        expiryDate: today.add(const Duration(days: 90)),
        storageLocation: 'Drawer',
      ),
    ]);

    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();
    await tester.tap(navigationLabel('Medicines'));
    await tester.pumpAndSettle();
    final screen = find.byType(MedicinesScreen);

    for (final section in [
      'Expired medicines',
      'Expiring soon',
      'Other medicines',
    ]) {
      await tester.scrollUntilVisible(
        find.text(section),
        200,
        scrollable: medicinesList(),
      );
      expect(find.text(section), findsOneWidget);
    }

    await chooseFilterOption(
      tester,
      'medicineCategoryFilter',
      MedicineType.capsule.label,
    );
    await tester.scrollUntilVisible(
      find.text('Older expired capsule'),
      200,
      scrollable: medicinesList(),
    );
    expect(find.text('Older expired capsule'), findsOneWidget);
    expect(
      find.descendant(of: screen, matching: find.text('Expired tablet')),
      findsNothing,
    );

    await chooseFilterOption(tester, 'medicineCategoryFilter', 'All types');
    await chooseFilterOption(tester, 'medicineStatusFilter', 'Expired');
    expect(find.text('Expiring soon'), findsNothing);
    expect(find.text('Expired medicines'), findsOneWidget);

    await chooseFilterOption(
      tester,
      'medicineSortOrder',
      'Expiry date · latest first',
    );
    await tester.scrollUntilVisible(
      find.text('Older expired capsule'),
      200,
      scrollable: medicinesList(),
    );
    expect(
      tester.getTopLeft(find.text('Expired tablet')).dy,
      lessThan(tester.getTopLeft(find.text('Older expired capsule')).dy),
    );

    await chooseFilterOption(tester, 'medicineStatusFilter', 'Low stock');
    await chooseFilterOption(
      tester,
      'medicineSortOrder',
      'Quantity · low to high',
    );
    await tester.scrollUntilVisible(
      find.text('Expiring liquid'),
      200,
      scrollable: medicinesList(),
    );
    expect(
      tester.getTopLeft(find.text('Expiring liquid')).dy,
      lessThan(tester.getTopLeft(find.text('Expired tablet')).dy),
    );

    await chooseFilterOption(
      tester,
      'medicineCategoryFilter',
      MedicineType.injection.label,
    );
    expect(find.text('No medicines match these filters'), findsOneWidget);
  });

  testWidgets('A medicine can be edited and removed', (tester) async {
    await tester.pumpWidget(const MedCabinetApp());
    await tester.pumpAndSettle();
    await tester.tap(navigationLabel('Medicines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add medicine'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'First name');
    await tester.enterText(find.byType(TextFormField).at(1), '5 mg');
    await tester.enterText(find.byType(TextFormField).at(2), '4');
    await tester.enterText(find.byType(TextFormField).at(4), 'Kitchen');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await selectExpiryDate(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.descendant(
        of: find.byType(MedicinesScreen),
        matching: find.byType(ListView),
      ),
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Medicine options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Updated name');
    await tester.enterText(find.byType(TextFormField).at(1), '8 mg');
    await tester.enterText(find.byType(TextFormField).at(2), '8');
    await tester.enterText(find.byType(TextFormField).at(4), 'Bathroom shelf');
    await tester.enterText(find.byType(TextFormField).at(5), '8901234567890');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Updated name'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(MedicinesScreen),
        matching: find.text('For Me  ·  8 left'),
      ),
      findsOneWidget,
    );
    final savedMedicine = (await LocalMedicineStorage().load()).single;
    expect(savedMedicine.name, 'Updated name');
    expect(savedMedicine.strength, '8 mg');
    expect(savedMedicine.quantity, 8);
    expect(savedMedicine.storageLocation, 'Bathroom shelf');
    expect(savedMedicine.barcode, '8901234567890');

    await tester.tap(find.byTooltip('Medicine options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete medicine?'), findsOneWidget);
    expect(
      find.text(
        'Delete Updated name from your cabinet? This cannot be undone.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Updated name'), findsWidgets);
    expect(await LocalMedicineStorage().load(), hasLength(1));

    await tester.tap(find.byTooltip('Medicine options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Updated name'), findsNothing);
    expect(await LocalMedicineStorage().load(), isEmpty);

    await tester.tap(navigationLabel('Home'));
    await tester.pumpAndSettle();
    for (final label in [
      'Total medicines',
      'Low stock',
      'Expiring soon',
      'Expired',
    ]) {
      final statCard = find.ancestor(
        of: find.text(label),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: statCard, matching: find.text('0')),
        findsOneWidget,
      );
    }
  });
}
