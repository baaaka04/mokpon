import SwiftUI


struct Type_CategoryView: View {
    
    private let categories: [CategoryEnum] = CategoryEnum.allCases
    @Binding var selection: CategoryEnum?
    @Binding var type: ExpensesType
    
    let columns: [GridItem] = [
        GridItem(.flexible(), spacing: nil, alignment: nil),
        GridItem(.flexible(), spacing: nil, alignment: nil),
    ]
    
    var body: some View {
        ZStack{
//Categories
            if type != .exchange {
                Menu {
                    ForEach(categories) { cat in
                        Button {
                            selection = cat
                            type = cat.type
                        } label: {
                            Label { Text(cat.name) } icon: { Image(systemName: cat.icon)  }
                        }
                    }
                    
                } label: {
                    Label(
                        title: {Text("\(selection?.name ?? "Category")")},
                        icon: {Image(systemName: "chevron.down")}
                    )
                    .font(.custom("DMSans-Regular", size: 10))
                    .padding(15)
                    .padding(.horizontal, 30)
                    .background(Image("Trapeze"))
                }
                .offset(y:35)
            }
//Type: Income/Expense
            Group {
                if type == .exchange {
                    Text("EXCHANGE")
                        .frame(height: 47)
                        .frame(maxWidth: .infinity)
                } else {
                    LazyVGrid (columns: columns) {
                        Button("INCOME") {
                            type = .income
                        }
                        .frame(height: 47)
                        .frame(maxWidth: .infinity)
                        .background(type == .income
                                    ? Color.expense_type.opacity(0.5)
                                    : Color.white.opacity(0),
                                    ignoresSafeAreaEdges: []
                        )

                        Button("EXPENSE") {
                            type = .expense
                        }
                        .frame(height: 47)
                        .frame(maxWidth: .infinity)
                        .background(type == .expense
                                    ? Color.expense_type.opacity(0.5)
                                    : Color.white.opacity(0),
                                    ignoresSafeAreaEdges: []
                        )
                    }
                }
            }
            .background(
                LinearGradient(
                    gradient:
                        Gradient(colors: [
                            Color.addbutton_main,
                            Color.addbutton_secondary,
                        ]),
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                ignoresSafeAreaEdges: []
            )
        }
    }
}

struct Type_CategoryView_Previews: PreviewProvider {
    static var previews: some View {
        Type_CategoryView(
            selection: .constant(.cat01),
            type: .constant(.expense)
        )
    }
}
