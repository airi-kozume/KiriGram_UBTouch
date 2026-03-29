import QtQuick 2.4
import QuickFlux 1.1
import "./"

ActionCreator {
    signal addUser(string userName, string firstName, string lastName)
    signal addContact(string phoneNumber, string firstName, string lastName, string userId)
    signal deleteUser(int userId)
    signal blockUser(int id)
    signal showUserInfo(var user, var chat)
}
