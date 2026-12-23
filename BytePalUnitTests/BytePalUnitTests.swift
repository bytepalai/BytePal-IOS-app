//
//  BytePalUnitTests.swift
//  BytePalUnitTests
//
//  Created by may on 8/6/20.
//  Copyright © 2020 BytePal-AI. All rights reserved.
//

import XCTest
import CoreData
@testable import BytePal

// Answers the calls of the app inside the test, no server is contacted
class FakeServer: URLProtocol {
    static var answer: String?
    static var body: [String: String] = [:]
    static var paths: [String] = []
    
    override class func canInit(with request: URLRequest) -> Bool { return true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { return request }
    override func startLoading() {
        FakeServer.paths.append(request.url!.path)
        if let stream = request.httpBodyStream {
            stream.open()
            var data = Data(); var buffer = [UInt8](repeating: 0, count: 4096)
            while case let count = stream.read(&buffer, maxLength: 4096), count > 0 { data.append(buffer, count: count) }
            FakeServer.body = (try? JSONSerialization.jsonObject(with: data)) as? [String: String] ?? [:]
        }
        guard let answer = FakeServer.answer else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        client?.urlProtocol(self, didReceive: HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(answer.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

class AuthenticationTests: XCTestCase {
    
    override func setUp() {
        URLProtocol.registerClass(FakeServer.self)
        FakeServer.answer = nil
        FakeServer.paths = []
        UserIDStore.delete()
    }
    
    override func tearDown() {
        URLProtocol.unregisterClass(FakeServer.self)
        UserIDStore.delete()
    }
    
    private func login(password: String = "example-password") -> String? {
        var result: String?
        let answered = expectation(description: "login")
        BytePalAuth().personalLogin(email: "a@example.com", password: password) { result = $0; answered.fulfill() }
        // The call must not block the screen, so nothing is known yet here
        XCTAssertNil(result)
        wait(for: [answered], timeout: 5)
        return result
    }
    
    // Messages in memory, so the ones of the simulator stay
    private func memoryStore() -> NSManagedObjectContext {
        let container = NSPersistentContainer(name: "BytePal", managedObjectModel: (UIApplication.shared.delegate as! AppDelegate).persistentContainer.managedObjectModel)
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        container.loadPersistentStores { _, error in XCTAssertNil(error) }
        return container.viewContext
    }
    
    func testLoginAnswers() {
        FakeServer.answer = "{\"user_id\": \"user-1\"}"
        XCTAssertEqual(login(), "user-1")
        FakeServer.answer = "Wrong Password"
        XCTAssertEqual(login(), wrongPasswordMessage)
        FakeServer.answer = "<html>502</html>"
        XCTAssertEqual(login(), "")
        FakeServer.answer = nil
        XCTAssertEqual(login(), "")
        XCTAssertEqual(FakeServer.paths, ["/login", "/login", "/login", "/login"])
    }
    
    func testQuotesInThePasswordArriveUnchanged() {
        FakeServer.answer = "{\"user_id\": \"user-1\"}"
        XCTAssertEqual(login(password: "a\"b\\c"), "user-1")
        XCTAssertEqual(FakeServer.body["password"], "a\"b\\c")
    }
    
    func testGoogleLoginSendsTheTokenAndCreatesTheAgent() {
        FakeServer.answer = "{\"user_id\": \"user-2\"}"
        let google = GoogleDelegate()
        let done = expectation(description: "google")
        google.finish(idToken: "token", email: "b@example.com", givenName: "Bo", familyName: "") { XCTAssertNil($0); done.fulfill() }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(google.userID, "user-2")
        XCTAssertTrue(google.signedIn)
        XCTAssertEqual(FakeServer.paths, ["/google", "/create_agent"])
    }
    
    func testMessagesLeft() {
        FakeServer.answer = "{\"messages_left\": \" 12 \"}"
        let done = expectation(description: "left")
        Messages().getMessagesLeft(userID: "user-1") { XCTAssertEqual($0, "12"); done.fulfill() }
        wait(for: [done], timeout: 5)
    }
    
    func testTheUserStaysLoggedInAndTheLogoutForgetsHim() throws {
        let moc = memoryStore()
        saveUserInformation(id: "user-1", email: "a@example.com", firstName: "A", lastName: "B", moc: moc, userInformation: UserInformation(), messages: Messages())
        XCTAssertEqual(readUserID(moc: moc), "user-1")
        XCTAssertNil(try moc.fetch(NSFetchRequest<User>(entityName: "User")).last?.id)
        SocialMediaAuth().logout()
        XCTAssertNil(UserIDStore.read())
        XCTAssertNil(readUserID(moc: moc))
    }
    
    func testTheIdOfAnOlderVersionIsMoved() throws {
        let moc = memoryStore()
        User(context: moc).id = "old-user"
        try moc.save()
        XCTAssertEqual(readUserID(moc: moc), "old-user")
        XCTAssertNil(try moc.fetch(NSFetchRequest<User>(entityName: "User")).last?.id)
        XCTAssertEqual(UserIDStore.read(), "old-user")
    }
    
    func testAnotherUserStartsWithAnEmptyChat() throws {
        let moc = memoryStore()
        let messages = Messages()
        func open(_ id: String) {
            saveUserInformation(id: id, email: "", firstName: "", lastName: "", moc: moc, userInformation: UserInformation(), messages: messages)
        }
        open("user-1")
        Message(context: moc).content = "hello"
        try moc.save()
        open("user-1")
        XCTAssertEqual(try moc.count(for: NSFetchRequest<Message>(entityName: "Message")), 1)
        open("user-2")
        XCTAssertEqual(try moc.count(for: NSFetchRequest<Message>(entityName: "Message")), 0)
    }
    
    // A store written with the first model must open with the new one, else the app stops at the start after an update
    func testTheMessagesOfAnOlderVersionAreKept() throws {
        let folder = Bundle.main.url(forResource: "BytePal", withExtension: "momd")!
        let old = NSManagedObjectModel(contentsOf: folder.appendingPathComponent("BytePal.mom"))!
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let first = NSPersistentStoreCoordinator(managedObjectModel: old)
        let store = try first.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: file)
        let moc = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        moc.persistentStoreCoordinator = first
        let row = NSManagedObject(entity: old.entitiesByName["Message"]!, insertInto: moc)
        row.setValue("hello", forKey: "content")
        try moc.save()
        try first.remove(store)
        
        let container = NSPersistentContainer(name: "BytePal", managedObjectModel: NSManagedObjectModel(contentsOf: folder)!)
        container.persistentStoreDescriptions = [NSPersistentStoreDescription(url: file)]
        container.loadPersistentStores { _, error in XCTAssertNil(error) }
        let kept = try container.viewContext.fetch(NSFetchRequest<NSManagedObject>(entityName: "Message"))
        XCTAssertEqual(kept.count, 1)
        XCTAssertEqual(kept.first?.value(forKey: "content") as? String, "hello")
        XCTAssertNil(kept.first?.value(forKey: "date"))
    }
    
    func testThePrivacyManifestIsInTheApp() {
        XCTAssertNotNil(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
    }
}
