//
//  SignupModel.swift
//  BytePal
//
//  Created by Scott Hom on 8/4/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

// State of the signup form written with Combine. Not used, SignupView.swift keeps its own state.
import Foundation
import Combine

// Checks that the four fields are filled
class SignUpViewModel: ObservableObject {
    
    // Starting to watch the fields
    init() {
        bindOutputs()
    }
    
    // Keeps the subscription alive as long as this object exists
    private var cancellables: [AnyCancellable] = []
    
    // Fields of the form
    @Published var email = ""
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var password = ""
    // True as long as one field is empty
    @Published var sinUpButtonDissabled = true
    
    // True when the four fields are filled
    var valiedCredentials: AnyPublisher<Bool, Never> {
        Publishers.CombineLatest4($email, $firstName, $lastName, $password)
            .map {
                if !$0.0.isEmpty, !$0.1.isEmpty, !$0.2.isEmpty, !$0.3.isEmpty {
                    return true
                } else {
                    return false
                }
            }
            .eraseToAnyPublisher()
    }
    
    // Not written, SignupView.swift does the call
    func signUp() {
        
    }
    
    // Updating the disabled state each time a field changes. assign(on: self) keeps a reference to this object,
    // so it is never freed
    private func bindOutputs() {
        valiedCredentials
            .map({ !$0 })
            .assign(to: \.sinUpButtonDissabled, on: self)
            .store(in: &cancellables)
    }
}
