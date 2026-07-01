import Foundation

protocol SearchProviding {
    func searchText(_ text: String)
    func searchImage(_ imageURL: URL)
}
