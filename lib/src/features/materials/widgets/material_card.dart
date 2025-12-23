import 'package:flutter/material.dart';
import '../materials_repository.dart' as model;

class MaterialCard extends StatelessWidget {
  final model.Material material;
  final bool isLocked;
  final VoidCallback onTap;

  const MaterialCard({
    super.key,
    required this.material,
    required this.isLocked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPdf = material.pdfUrl != null && material.pdfUrl!.isNotEmpty;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.white.withOpacity(0.05),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1E1E1E),
                const Color(0xFF252525),
              ],
            ),
          ),
          child: Row(
            children: [
              // Icon Section
              Container(
                width: 100,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: isPdf
                      ? Colors.red.withOpacity(0.1)
                      : Colors.blue.withOpacity(0.1),
                  border: Border(
                    right: BorderSide(
                      color: Colors.white.withOpacity(0.05),
                    ),
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isPdf
                            ? Icons.picture_as_pdf_rounded
                            : Icons.article_rounded,
                        size: 40,
                        color: isPdf ? Colors.redAccent : Colors.blueAccent,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isPdf ? 'E-BOOK' : 'ARTICLE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isPdf ? Colors.redAccent : Colors.blueAccent,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Content Section
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              material.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                height: 1.2,
                              ),
                            ),
                          ),
                          if (material.isPremium)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.5),
                                ),
                              ),
                              child: const Icon(
                                Icons.star_rounded,
                                size: 12,
                                color: Colors.amber,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        material.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Lock/Action Section
              if (isLocked)
                Container(
                  width: 50,
                  height: double.infinity,
                  color: Colors.black.withOpacity(0.3),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Colors.grey,
                  ),
                )
              else
                SizedBox(
                  width: 50,
                  height: double.infinity,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
