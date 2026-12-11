// Лабораторна робота №3 (Лекція №5) — Завдання №4
// Практика з Debug Memory Graph
//
// Хід виконання (стартовий проєкт «Contacts» з туторіалу raywenderlich.com про ARC):
//  1. Завантажити starter project і запустити його на симуляторі.
//  2. Видалити кілька рядків таблиці свайпом (swipe to delete).
//  3. Натиснути кнопку Debug Memory Graph на панелі дебагера Xcode.
//  4. У лівій панелі з'являються фіолетові знаки оклику (!) біля Contact та Number —
//     це об'єкти, які мали б звільнитися, але утримуються циклом посилань.
//  5. Вибравши підсвічений об'єкт, бачимо граф: Contact → Number → Contact (strong ↔ strong).
//  6. За конвенцією Apple батьківський об'єкт має сильне посилання на дочірній,
//     а не навпаки: Contact (батько) володіє Number (дитина).
//  7. Замінюємо властивість contact у Number на unowned (код нижче).
//  8. Повторний запуск: після видалення рядків фіолетових попереджень немає,
//     у логах викликаються deinit обох об'єктів — проблема зникла.
//
// Нижче — виправлені моделі з проєкту та демонстрація для Playground.

class Number {
    unowned var contact: Contact      // було: var contact: Contact  (strong → цикл)
    var number: Int

    init(number: Int, contact: Contact) {
        self.number = number
        self.contact = contact
        print("Number init: \(number)")
    }

    deinit {
        print("Number deinit: \(number)")
    }
}

class Contact {
    var number: Number?               // батько тримає дитину сильно
    let name: String

    init(name: String) {
        self.name = name
        print("Contact init: \(name)")
    }

    deinit {
        print("Contact deinit: \(name)")
    }
}

// Демонстрація: аналог видалення рядка з таблиці
do {
    let contact = Contact(name: "Marina")
    contact.number = Number(number: 380_501_234, contact: contact)
    print("\(contact.name): \(contact.number!.number), власник номера: \(contact.number!.contact.name)")
}
// → Contact deinit: Marina
// → Number deinit: 380501234
