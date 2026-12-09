import 'package:flutter/material.dart';

/// Simple English / French translations.
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static const supportedLocales = [Locale('en'), Locale('fr')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _values = {
    'en': {
      'appTitle': 'E-Shop',
      'products': 'Products',
      'cart': 'Cart',
      'myCart': 'My cart',
      'settings': 'Settings',
      'login': 'Login',
      'logout': 'Logout',
      'register': 'Register',
      'createAccount': 'Create account',
      'name': 'Name',
      'email': 'Email',
      'password': 'Password',
      'confirmPassword': 'Confirm password',
      'addToCart': 'Add to cart',
      'addedToCart': 'Added to cart',
      'loginRequired': 'Please log in to use the shopping cart',
      'emptyCart': 'Your cart is empty',
      'total': 'Total',
      'clearCart': 'Clear cart',
      'clearCartConfirm': 'Remove all products from the cart?',
      'cancel': 'Cancel',
      'confirm': 'Confirm',
      'remove': 'Remove',
      'removed': 'Product removed',
      'theme': 'Theme',
      'light': 'Light',
      'dark': 'Dark',
      'language': 'Language',
      'english': 'English',
      'french': 'French',
      'account': 'Account',
      'guest': 'Guest (not logged in)',
      'retry': 'Retry',
      'loadError': 'Could not load products',
      'noAccount': "Don't have an account? Register",
      'haveAccount': 'Already have an account? Login',
      'requiredField': 'This field is required',
      'invalidEmail': 'Enter a valid email',
      'passwordTooShort': 'At least 4 characters, letters and numbers only',
      'passwordsDontMatch': 'Passwords do not match',
      'invalid_credentials': 'Wrong email or password',
      'email_taken': 'This email is already used',
      'session_expired': 'Session expired, please log in again',
      'welcome': 'Welcome',
      'search': 'Search products',
      'noResults': 'No products found',
      'description': 'Description',
      'category': 'Category',
      'quantity': 'Quantity',
      'browseProducts': 'Browse products',
    },
    'fr': {
      'appTitle': 'E-Shop',
      'products': 'Produits',
      'cart': 'Panier',
      'myCart': 'Mon panier',
      'settings': 'Paramètres',
      'login': 'Connexion',
      'logout': 'Déconnexion',
      'register': "S'inscrire",
      'createAccount': 'Créer un compte',
      'name': 'Nom',
      'email': 'E-mail',
      'password': 'Mot de passe',
      'confirmPassword': 'Confirmer le mot de passe',
      'addToCart': 'Ajouter au panier',
      'addedToCart': 'Ajouté au panier',
      'loginRequired': 'Connectez-vous pour utiliser le panier',
      'emptyCart': 'Votre panier est vide',
      'total': 'Total',
      'clearCart': 'Vider le panier',
      'clearCartConfirm': 'Retirer tous les produits du panier ?',
      'cancel': 'Annuler',
      'confirm': 'Confirmer',
      'remove': 'Supprimer',
      'removed': 'Produit supprimé',
      'theme': 'Thème',
      'light': 'Clair',
      'dark': 'Sombre',
      'language': 'Langue',
      'english': 'Anglais',
      'french': 'Français',
      'account': 'Compte',
      'guest': 'Invité (non connecté)',
      'retry': 'Réessayer',
      'loadError': 'Impossible de charger les produits',
      'noAccount': "Pas de compte ? S'inscrire",
      'haveAccount': 'Déjà un compte ? Se connecter',
      'requiredField': 'Ce champ est obligatoire',
      'invalidEmail': 'Entrez un e-mail valide',
      'passwordTooShort': 'Au moins 4 caractères, lettres et chiffres seulement',
      'passwordsDontMatch': 'Les mots de passe ne correspondent pas',
      'invalid_credentials': 'E-mail ou mot de passe incorrect',
      'email_taken': 'Cet e-mail est déjà utilisé',
      'session_expired': 'Session expirée, reconnectez-vous',
      'welcome': 'Bienvenue',
      'search': 'Rechercher des produits',
      'noResults': 'Aucun produit trouvé',
      'description': 'Description',
      'category': 'Catégorie',
      'quantity': 'Quantité',
      'browseProducts': 'Voir les produits',
    },
  };

  String tr(String key) {
    return _values[locale.languageCode]?[key] ?? _values['en']![key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'fr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension LocalizationX on BuildContext {
  /// Usage: `context.tr('login')`
  String tr(String key) => AppLocalizations.of(this).tr(key);
}
