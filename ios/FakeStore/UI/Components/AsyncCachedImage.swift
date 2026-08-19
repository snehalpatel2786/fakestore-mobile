import SwiftUI

struct AsyncCachedImage: View {
    let url: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil

    var body: some View {
        AsyncImage(url: URL(string: url)) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            case .failure:
                VStack {
                    Image(systemName: "photo.fill")
                        .font(.title)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                    Text("Image unavailable")
                        .font(AppTheme.Fonts.caption)
                        .foregroundStyle(AppTheme.Colors.secondaryLabel)
                }
            case .empty:
                ProgressView()
            @unknown default:
                EmptyView()
            }
        }
        .frame(width: width, height: height)
    }
}
