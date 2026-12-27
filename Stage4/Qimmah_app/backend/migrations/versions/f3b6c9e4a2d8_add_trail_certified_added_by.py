"""add isCertified and addedBy to trails

Revision ID: f3b6c9e4a2d8
Revises: e2a5b8d3f1c7
"""
import sqlalchemy as sa
from alembic import op

revision = 'f3b6c9e4a2d8'
down_revision = 'e2a5b8d3f1c7'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('trails', sa.Column('isCertified', sa.Boolean(), nullable=False,
                                      server_default=sa.false()))
    op.add_column('trails', sa.Column('addedBy', sa.String(40), nullable=True))
    # المسارات الموجودة وقت التحديث هي المعتمدة
    trails = sa.table('trails', sa.column('isCertified', sa.Boolean()))
    op.execute(trails.update().values(isCertified=sa.true()))


def downgrade():
    op.drop_column('trails', 'addedBy')
    op.drop_column('trails', 'isCertified')
