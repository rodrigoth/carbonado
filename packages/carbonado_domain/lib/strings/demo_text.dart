// ---------------------------------------------------------------------------
// Names of the demo data
// ---------------------------------------------------------------------------

enum DemoText {
  checking('Checking', 'Compte courant', 'Conta corrente'),
  creditCard('Credit card', 'Carte de crédit', 'Cartão de crédito'),
  savings('Savings', 'Livret', 'Poupança'),
  stocks('Stocks', 'Actions', 'Ações'),
  crypto('Crypto', 'Crypto', 'Cripto'),
  salary('Salary', 'Salaire', 'Salário'),
  freelance('Freelance', 'Missions freelance', 'Freelance'),
  giftsReceived('Gifts received', 'Cadeaux reçus', 'Presentes recebidos'),
  rent('Rent', 'Loyer', 'Aluguel'),
  groceries('Groceries', 'Courses', 'Supermercado'),
  restaurants('Restaurants', 'Restaurants', 'Restaurantes'),
  car('Car', 'Voiture', 'Carro'),
  utilities('Utilities', 'Électricité et eau', 'Luz e água'),
  internet('Internet', 'Internet', 'Internet'),
  health('Health', 'Santé', 'Saúde'),
  entertainment('Entertainment', 'Loisirs', 'Lazer'),
  travel('Travel', 'Voyages', 'Viagens'),
  gym('Gym', 'Salle de sport', 'Academia'),
  scooterInsurance('Scooter insurance', 'Assurance scooter', 'Seguro da scooter'),
  carLoan('Car loan', 'Crédit auto', 'Financiamento do carro'),
  emergencyFund('Emergency fund', 'Épargne de précaution', 'Reserva de emergência'),
  vacationFund('Vacation fund', 'Épargne vacances', 'Reserva para férias'),
  employer('ACME Corp', 'ACME', 'ACME'),
  landlord('Landlord', 'Propriétaire', 'Proprietário'),
  powerCompany('City Power', 'Énergie de la ville', 'Energia da cidade'),
  internetProvider('FiberNet', 'FiberNet', 'FiberNet'),
  carLender('Auto Bank', 'Banque Auto', 'Banco Auto'),
  client('Client', 'Client', 'Cliente'),
  market('Market', 'Supermarché', 'Mercado'),
  bistro('Bistro', 'Bistrot', 'Bistrô'),
  gasStation('Gas station', 'Station-service', 'Posto de gasolina'),
  pharmacy('Pharmacy', 'Pharmacie', 'Farmácia'),
  cinema('Cinema', 'Cinéma', 'Cinema'),
  weekendTrip('Weekend trip', 'Week-end', 'Viagem de fim de semana'),
  airline('Airline', 'Compagnie aérienne', 'Companhia aérea'),
  family('Family', 'Famille', 'Família'),
  monthlySaving('Monthly saving', 'Épargne mensuelle', 'Poupança mensal'),
  monthlyInvestment('Monthly investment', 'Investissement mensuel', 'Investimento mensal'),
  cardPayment('Card payment', 'Règlement de la carte', 'Pagamento da fatura'),
  partialSale('Partial sale', 'Vente partielle', 'Venda parcial'),
  interest('Interest', 'Intérêts', 'Juros');

  final String english;
  final String french;
  final String portuguese;

  const DemoText(this.english, this.french, this.portuguese);
}
