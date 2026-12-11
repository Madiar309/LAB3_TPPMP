// Лабораторна робота №3 (Лекція №5) — Завдання №1
// Робота з пам'яттю: ARC, deinit, strong reference cycle (Playground)

// 1–3. Клас Person з властивістю name, логами в init та deinit
class Person {
    let name: String
    var child: Son?                 // п.7: властивість child (strong — батько володіє дитиною)

    init(name: String) {
        self.name = name
        print("Person init: \(name)")
    }

    deinit {
        print("Person deinit: \(name)")
    }
}

// 7. Клас Son з властивістю parent та логами в init/deinit.
//    п.10 (виправлено): parent — weak, тому циклу сильних посилань немає.
class Son {
    let name: String
    weak var parent: Person?

    init(name: String) {
        self.name = name
        print("Son init: \(name)")
    }

    deinit {
        print("Son deinit: \(name)")
    }
}

// Версія ДО виправлення (п.8–9): обидва посилання strong → retain cycle
class LeakyPerson {
    let name: String
    var child: LeakySon?
    init(name: String) { self.name = name; print("LeakyPerson init: \(name)") }
    deinit { print("LeakyPerson deinit: \(name)") }
}

class LeakySon {
    let name: String
    var parent: LeakyPerson?        // strong — причина циклу
    init(name: String) { self.name = name; print("LeakySon init: \(name)") }
    deinit { print("LeakySon deinit: \(name)") }
}

// 4–5. Об'єкт на верхньому рівні playground живе до кінця виконання —
//      лог з deinit не з'являється ніколи.
let globalPerson = Person(name: "Global Ivan")

// 6. Той самий об'єкт у власному scope — після виходу з do {} лічильник = 0, викликається deinit
print("\n--- п.6: scope ---")
do {
    let scopedPerson = Person(name: "Scoped Petro")
    print("У scope: \(scopedPerson.name)")
}
// → Person deinit: Scoped Petro

// 8–9. Person ↔ Son зі strong-посиланнями: після виходу зі scope deinit НЕ викликається
print("\n--- п.8–9: retain cycle ---")
do {
    let father = LeakyPerson(name: "Leaky Father")
    let son = LeakySon(name: "Leaky Son")
    father.child = son
    son.parent = father
}
// → жодного deinit: об'єкти тримають один одного (memory leak)

// 10. Виправлено через weak var parent — deinit викликається для кожного об'єкта
print("\n--- п.10: weak reference ---")
do {
    let father = Person(name: "Father")
    let son = Son(name: "Son")
    father.child = son
    son.parent = father
    print("Батько сина: \(son.parent?.name ?? "nil")")
}
// → Person deinit: Father
// → Son deinit: Son
