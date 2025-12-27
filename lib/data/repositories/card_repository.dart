import '../models/card_model.dart';

abstract class CardRepository {
  Future<List<CardModel>> getCards(String userId);
  Future<void> addCard(CardModel card);
}

class CardRepositoryImpl implements CardRepository {
  // final FirestoreService _firestoreService;
  
  // CardRepositoryImpl(this._firestoreService);

  @override
  Future<List<CardModel>> getCards(String userId) async {
    // TODO: implement getCards
    return [];
  }

  @override
  Future<void> addCard(CardModel card) async {
    // TODO: implement addCard
  }
}
