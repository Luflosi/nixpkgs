{ python3Packages }: with python3Packages; toPythonApplication (rns.override {
  withLxmf = true;
})
