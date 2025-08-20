import 'dart:async';
import 'dart:io';

class Livro {
  String titulo;
  String autor;
  bool disponivel;

  Livro(this.titulo, this.autor, {this.disponivel = true});

  @override
  String toString() => '"$titulo" — $autor [${disponivel ? "Disponível" : "Indisponível"}]';
}

class Usuario {
  String nome;
  List<Livro> livrosEmprestados = [];

  Usuario(this.nome);

  void emprestar(Livro livro) {
    livrosEmprestados.add(livro);
  }

  void devolver(Livro livro) {
    livrosEmprestados.remove(livro);
  }

  void mostrarLivros() {
    print("\n--- Livros de $nome ---");
    if (livrosEmprestados.isEmpty) {
      print(" Nenhum livro emprestado.");
    } else {
      for (var l in livrosEmprestados) {
        print(" • ${l.titulo} — ${l.autor}");
      }
    }
  }
}

class Biblioteca {
  List<Livro> catalogo = [];
  List<Usuario> usuarios = [];

  void adicionarLivro(Livro livro) {
    catalogo.add(livro);
    print('\n✅ Livro adicionado com sucesso: "${livro.titulo}"');
  }

  void excluirLivro(String titulo) {
    final tamanhoAntes = catalogo.length;
    catalogo.removeWhere((livro) => livro.titulo.toLowerCase() == titulo.toLowerCase());
    final tamanhoDepois = catalogo.length;
    if (tamanhoDepois < tamanhoAntes) {
      print('\n✅ Livro "$titulo" removido com sucesso.');
    } else {
      print('\n❌ Falha: Livro "$titulo" não encontrado no catálogo.');
    }
  }

  void registrarUsuario(Usuario usuario) {
    usuarios.add(usuario);
  }

  void adicionarUsuario(Usuario usuario) {
    if (usuarios.any((u) => u.nome.toLowerCase() == usuario.nome.toLowerCase())) {
      print('\n❌ Usuário "${usuario.nome}" já existe.');
    } else {
      usuarios.add(usuario);
      print('\n✅ Usuário "${usuario.nome}" adicionado com sucesso.');
    }
  }

  void excluirUsuario(String nome) {
    final tamanhoAntes = usuarios.length;
    usuarios.removeWhere((u) => u.nome.toLowerCase() == nome.toLowerCase());
    final tamanhoDepois = usuarios.length;
    if (tamanhoDepois < tamanhoAntes) {
      print('\n✅ Usuário "$nome" removido com sucesso.');
    } else {
      print('\n❌ Usuário "$nome" não encontrado.');
    }
  }

  void mostrarUsuarios() {
    print("\n👤 === Lista de Usuários ===");
    if (usuarios.isEmpty) {
      print(" Nenhum usuário cadastrado.");
    } else {
      for (var u in usuarios) {
        print(" • ${u.nome}");
      }
    }
  }

  Future<void> emprestarLivro(String titulo, Usuario usuario) async {
    print("\n🔄 Processando empréstimo de '$titulo' para ${usuario.nome}...");
    await Future.delayed(Duration(milliseconds: 500));

    try {
      var livro = catalogo.firstWhere((l) => l.titulo.toLowerCase() == titulo.toLowerCase());
      if (!livro.disponivel) {
        print('❌ Falha: "${livro.titulo}" já está indisponível.');
        return;
      }
      livro.disponivel = false;
      usuario.emprestar(livro);
      print('✅ Sucesso: "${livro.titulo}" emprestado para ${usuario.nome}!');
    } catch (e) {
      print("❌ Falha: livro '$titulo' não encontrado no catálogo.");
    }
  }

  Future<void> devolverLivro(String titulo, Usuario usuario) async {
    print("\n🔄 Processando devolução de '$titulo' por ${usuario.nome}...");
    await Future.delayed(Duration(milliseconds: 500));

    try {
      var livro = usuario.livrosEmprestados.firstWhere((l) => l.titulo.toLowerCase() == titulo.toLowerCase());
      livro.disponivel = true;
      usuario.devolver(livro);
      print('✅ Sucesso: "${livro.titulo}" devolvido por ${usuario.nome}!');
    } catch (e) {
      print("❌ Falha: ${usuario.nome} não possui o livro '$titulo'.");
    }
  }

  void mostrarCatalogo() {
    print("\n📚 === Catálogo da Biblioteca ===");
    if (catalogo.isEmpty) {
      print(" O catálogo está vazio.");
    } else {
      for (var l in catalogo) {
        print(" • $l");
      }
    }
  }
}

// --- FUNÇÕES DO MENU ---

void mostrarMenu() {
  print("\n--- Sistema de Biblioteca ---");
  print("1. Adicionar novo livro");
  print("2. Mostrar catálogo completo");
  print("3. Excluir um livro");
  print("4. Realizar empréstimo");
  print("5. Registrar devolução");
  print("6. Adicionar usuário");
  print("7. Excluir usuário");
  print("8. Visualizar usuários");
  print("0. Sair");
  print("-----------------------------");
  print("Escolha uma opção: ");
}

String _lerEntrada(String prompt) {
  stdout.write(prompt);
  return stdin.readLineSync()?.trim() ?? '';
}

// --- FUNÇÃO PRINCIPAL COM O LOOP DO MENU ---

Future<void> main() async {
  var biblioteca = Biblioteca();

  // Dados iniciais para demonstração
  biblioteca.adicionarLivro(Livro("Clean Code", "Robert C. Martin"));
  biblioteca.adicionarLivro(Livro("Effective Dart", "Dart Team"));
  biblioteca.registrarUsuario(Usuario("Grimm"));
  biblioteca.registrarUsuario(Usuario("Maria"));

  print("\n--- Bem-vindo ao Sistema da Biblioteca! ---");
  _lerEntrada("\nPressione Enter para iniciar...");

  while (true) {
    print('\x1B[2J\x1B[0;0H');
    mostrarMenu();
    var escolha = stdin.readLineSync();

    switch (escolha) {
      case '1':
        print("\n--- Adicionar Novo Livro ---");
        final titulo = _lerEntrada("Digite o título: ");
        final autor = _lerEntrada("Digite o autor: ");
        if (titulo.isNotEmpty && autor.isNotEmpty) {
          biblioteca.adicionarLivro(Livro(titulo, autor));
        } else {
          print("\n❌ Título e autor não podem ser vazios.");
        }
        break;

      case '2':
        biblioteca.mostrarCatalogo();
        break;

      case '3':
        print("\n--- Excluir Livro ---");
        final titulo = _lerEntrada("Digite o título do livro a ser excluído: ");
        if (titulo.isNotEmpty) {
          biblioteca.excluirLivro(titulo);
        } else {
          print("\n❌ Título não pode ser vazio.");
        }
        break;

      case '4':
        print("\n--- Realizar Empréstimo ---");
        final titulo = _lerEntrada("Digite o título do livro: ");
        final nomeUsuario = _lerEntrada("Digite o nome do usuário: ");
        try {
          var usuario = biblioteca.usuarios.firstWhere((u) => u.nome.toLowerCase() == nomeUsuario.toLowerCase());
          await biblioteca.emprestarLivro(titulo, usuario);
        } catch (e) {
          print("\n❌ Usuário '$nomeUsuario' não encontrado.");
        }
        break;

      case '5':
        print("\n--- Registrar Devolução ---");
        final titulo = _lerEntrada("Digite o título do livro: ");
        final nomeUsuario = _lerEntrada("Digite o nome do usuário: ");
        try {
          var usuario = biblioteca.usuarios.firstWhere((u) => u.nome.toLowerCase() == nomeUsuario.toLowerCase());
          await biblioteca.devolverLivro(titulo, usuario);
        } catch (e) {
          print("\n❌ Usuário '$nomeUsuario' não encontrado.");
        }
        break;

      case '6':
        print("\n--- Adicionar Usuário ---");
        final nome = _lerEntrada("Digite o nome do usuário: ");
        if (nome.isNotEmpty) {
          biblioteca.adicionarUsuario(Usuario(nome));
        } else {
          print("\n❌ Nome não pode ser vazio.");
        }
        break;

      case '7':
        print("\n--- Excluir Usuário ---");
        final nome = _lerEntrada("Digite o nome do usuário a ser excluído: ");
        if (nome.isNotEmpty) {
          biblioteca.excluirUsuario(nome);
        } else {
          print("\n❌ Nome não pode ser vazio.");
        }
        break;

      case '8':
        biblioteca.mostrarUsuarios();
        break;

      case '0':
        print("\nSaindo do sistema. Até logo!");
        return;

      default:
        print("\nOpção inválida. Por favor, tente novamente.");
    }

    if (escolha != '0') {
      _lerEntrada("\nPressione Enter para continuar...");
    }
  }
}