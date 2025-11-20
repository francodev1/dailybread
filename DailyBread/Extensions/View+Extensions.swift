//
//  View+Extensions.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

// MARK: - View Extensions

extension View {
    /// Aplica shadow style do tema
    func themeShadow(_ style: AppTheme.Shadow.ShadowStyle = AppTheme.Shadow.md) -> some View {
        self.shadow(color: .black.opacity(0.1), radius: style.radius, x: style.x, y: style.y)
    }
    
    /// Esconde teclado
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Date Extensions

extension Date {
    func timeAgo() -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.second, .minute, .hour, .day, .weekOfYear, .month, .year], from: self, to: now)
        
        if let year = components.year, year > 0 {
            return year == 1 ? "1 ano atrás" : "\(year) anos atrás"
        }
        if let month = components.month, month > 0 {
            return month == 1 ? "1 mês atrás" : "\(month) meses atrás"
        }
        if let week = components.weekOfYear, week > 0 {
            return week == 1 ? "1 semana atrás" : "\(week) semanas atrás"
        }
        if let day = components.day, day > 0 {
            return day == 1 ? "1 dia atrás" : "\(day) dias atrás"
        }
        if let hour = components.hour, hour > 0 {
            return hour == 1 ? "1 hora atrás" : "\(hour) horas atrás"
        }
        if let minute = components.minute, minute > 0 {
            return minute == 1 ? "1 minuto atrás" : "\(minute) minutos atrás"
        }
        return "Agora"
    }
}

// MARK: - String Extensions

extension String {
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: self)
    }
    
    func truncated(to length: Int, trailing: String = "...") -> String {
        if self.count > length {
            return String(self.prefix(length)) + trailing
        }
        return self
    }
}
